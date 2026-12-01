require "term-vt/vt/screen"
require "sync/mutex"

module IntermsTerminal
  extend self

  VERSION = "0.1.0"

  class Terminal
    @mutex = Sync::Mutex.new
    @screen : Term::VT::Screen
    @rows : Int32
    @columns : Int32
    @scrollback : Int32
    @reflow : Bool
    
    def initialize(
      @rows : Int32 = 24,
      @columns : Int32 = 80,
      @scrollback : Int32 = 10_000,
      @reflow : Bool = false
    )
      raise ArgumentError.new("Rows and columns must be positive") if @rows <= 0 || @columns <= 0
      raise ArgumentError.new("Scrollback cannot be negative") if @scrollback < 0
      @screen = Term::VT::Screen.new(@rows, @columns, @scrollback, reflow: @reflow)
    end
    
    def feed(chunk : String | Bytes) : self
      @mutex.synchronize { @screen.feed(chunk) }
      self
    end
    
    def resize(rows : Int32, columns : Int32) : self
      raise ArgumentError.new("Rows and columns must be positive") if rows <= 0 || columns <= 0
      @mutex.synchronize do
        @screen.resize(rows, columns)
        @rows, @columns = rows, columns
      end
      self
    end
    
    def reset : self
      @mutex.synchronize do
        @screen = Term::VT::Screen.new(@rows, @columns, @scrollback, reflow: @reflow)
      end
      self
    end
    
    def rows : Int32
      @mutex.synchronize { @rows }
    end
    
    def columns : Int32
      @mutex.synchronize { @columns }
    end
    
    def unhandled : Array(String)
      @mutex.synchronize { @screen.unhandled.dup }
    end
    
    def snapshot : Snapshot
      screen = @mutex.synchronize { @screen.dup }
      build_snapshot(screen)
    end
    
    def text : String
      snapshot.text
    end
    
    private def build_snapshot(screen : Term::VT::Screen) : Snapshot
      lines = history_lines(screen)
      cursor = screen.cursor
      pending = [] of Term::VT::Cell
      last_row = last_used_row(screen, cursor[:row])
      last_row.times do |row|
        pending.concat(screen_row(screen, row, cursor))
        next if !screen.alt_screen? && screen.row_wrapped?(row)
        lines << Line.new(pending)
        pending = [] of Term::VT::Cell
      end
      if last_row >= 0 && (row_has_content?(screen, last_row) || cursor[:col] > 0)
        pending.concat(screen_row(screen, last_row, cursor))
      end
      lines << Line.new(pending) unless pending.empty?
      Snapshot.new(lines, screen.rows, screen.cols, cursor, screen.unhandled.dup)
    end
    
    private def history_lines(screen : Term::VT::Screen) : Array(Line)
      return [] of Line if screen.alt_screen?
      screen.scrollback_text.map { |line| Line.from_text(line) }
    end
    
    private def last_used_row(screen : Term::VT::Screen, cursor_row : Int32) : Int32
      last = cursor_row
      screen.rows.times do |row|
        last = row if row_has_content?(screen, row)
      end
      last
    end
    
    private def row_has_content?(screen : Term::VT::Screen, row : Int32) : Bool
      screen.cols.times.any? do |column|
        cell = screen.cell(row, column)
        !cell.blank? || !cell.style.default?
      end
    end
    
    private def screen_row(
      screen : Term::VT::Screen,
      row : Int32,
      cursor : NamedTuple(row: Int32, col: Int32)
    ) : Array(Term::VT::Cell)
      last = screen.cols - 1
      while last >= 0
        cell = screen.cell(row, last)
        break unless cell.blank? && cell.style.default?
        last -= 1
      end
      last = {last, cursor[:col] - 1}.max if row == cursor[:row]
      last = screen.cols - 1 if !screen.alt_screen? && screen.row_wrapped?(row)
      return [] of Term::VT::Cell if last < 0
      Array(Term::VT::Cell).new(last + 1) { |column| screen.cell(row, column) }
    end
    
    struct Line
      @cells : Array(Term::VT::Cell)
    
      def initialize(cells : Array(Term::VT::Cell))
        @cells = cells.dup
      end
    
      def self.from_text(text : String) : self
        cells = [] of Term::VT::Cell
        text.each_char { |char| append_text_cell(cells, char) }
        new(cells)
      end
    
      def cells : Array(Term::VT::Cell)
        @cells.dup
      end
    
      def empty? : Bool
        @cells.empty?
      end
    
      def width : Int32
        @cells.sum { |cell| cell.continuation ? 0 : cell_width(cell) }
      end
    
      def text : String
        String.build do |io|
          @cells.each do |cell|
            next if cell.continuation
            io << cell.char
            io << cell.extras if cell.extras
          end
        end
      end
    
      def render(start_column : Int32 = 0, width : Int32 = Int32::MAX) : String
        return "" if width <= 0
        render_cells(start_column.clamp(0, Int32::MAX), width)
      end
    
      def wrap(max_width : Int32) : Array(Line)
        raise ArgumentError.new("Width must be positive") if max_width <= 0
        rows = [] of Line
        current = [] of Term::VT::Cell
        used = 0
        index = 0
    
        while index < @cells.size
          cell = @cells[index]
          if cell.continuation
            index += 1
            next
          end
    
          width = cell_width(cell)
          if used > 0 && used + width > max_width
            rows << Line.new(current)
            current = [] of Term::VT::Cell
            used = 0
          end
          current << cell
          current << @cells[index + 1] if width == 2 && @cells[index + 1]?.try(&.continuation)
          used += width
          index += width
        end
    
        rows << Line.new(current)
        rows
      end
    
      private def render_cells(start_column : Int32, width : Int32) : String
        column = 0
        written = 0
        current_style = Term::VT::Style::DEFAULT
        String.build do |io|
          @cells.each do |cell|
            next if cell.continuation
            column_width = cell_width(cell)
            if column + column_width <= start_column
              column += column_width
              next
            end
            if column < start_column
              partial = {column + column_width - start_column, width - written}.min
              io << " " * partial
              written += partial
            elsif written + column_width <= width
              if cell.style != current_style
                append_style(io, cell.style, current_style)
                current_style = cell.style
              end
              io << cell.char
              io << cell.extras if cell.extras
              written += column_width
            else
              break
            end
            column += column_width
            break if written >= width
          end
          io << "\e[0m" unless current_style.default?
        end
      end
    
    
      private def append_style(
        io : IO,
        style : Term::VT::Style,
        previous : Term::VT::Style
      ) : Nil
        if style.default?
          io << "\e[0m"
          return
        end
    
        io << "\e[0m" unless previous.default?
        codes = [] of String
        codes << "1" if style.bold
        codes << "2" if style.dim
        codes << "3" if style.italic
        codes << "4" if style.underline
        codes << "5" if style.blink
        codes << "7" if style.inverse
        codes << "8" if style.hidden
        codes << "9" if style.strikethrough
        append_color(codes, style.fg, 38)
        append_color(codes, style.bg, 48)
        io << "\e[" << codes.join(';') << "m" unless codes.empty?
      end
    
      private def append_color(codes : Array(String), color : Term::VT::Color, prefix : Int32) : Nil
        case color.kind
        when Term::VT::Color::Kind::Indexed
          index = color.index.to_i
          if index < 8
            codes << (prefix == 38 ? 30 + index : 40 + index).to_s
          elsif index < 16
            codes << (prefix == 38 ? 90 + index - 8 : 100 + index - 8).to_s
          else
            codes.concat([prefix.to_s, "5", index.to_s])
          end
        when Term::VT::Color::Kind::RGB
          codes.concat([prefix.to_s, "2", color.red.to_s, color.green.to_s, color.blue.to_s])
        end
      end
    
      private def self.append_text_cell(cells : Array(Term::VT::Cell), char : Char) : Nil
        width = Term::VT::Width.of(char)
        if width == 0 && !cells.empty?
          index = cells.size - 1
          index -= 1 if cells[index].continuation
          previous = cells[index]
          cells[index] = Term::VT::Cell.new(
            char: previous.char, style: previous.style, width: previous.width,
            continuation: previous.continuation,
            extras: (previous.extras || "") + char.to_s
          )
        elsif width == 2
          cells << Term::VT::Cell.new(char: char, width: 2_i8)
          cells << Term::VT::Cell.new(continuation: true)
        else
          cells << Term::VT::Cell.new(char: char, width: width.to_i8)
        end
      end
    
      private def cell_width(cell : Term::VT::Cell) : Int32
        width = cell.width.to_i
        width > 0 ? width : 1
      end
    end
    
    struct Snapshot
      @lines : Array(Line)
      getter rows : Int32
      getter columns : Int32
      getter cursor : NamedTuple(row: Int32, col: Int32)
      getter unhandled : Array(String)
    
      def initialize(lines : Array(Line), @rows : Int32, @columns : Int32,
                     @cursor : NamedTuple(row: Int32, col: Int32), unhandled : Array(String))
        @lines = lines.dup
        @unhandled = unhandled.dup
      end
    
      def lines : Array(Line)
        @lines.dup
      end
    
      def text : String
        @lines.map(&.text).join("\n")
      end
    end
    
  end
end
