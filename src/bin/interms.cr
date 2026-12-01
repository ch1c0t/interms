require "./interms/*"

VERSION = "0.1.0"

case ARGV.size
when 1
  case ARGV[0]
  when "-v", "version", "--version"
    puts VERSION
    exit
  when "-h", "help", "--help"
    print_help
    exit
  end
end

require "../interms"

shell : String | Symbol = ENV["SHELL"]? || "/bin/sh"
shell = "/bin/sh" if shell == ""
name = "shell"
cwd : String? = nil
command : Array(String)? = nil
shell_option = false

arguments = ARGV.dup
until arguments.empty?
  argument = arguments.shift
  case argument
  when "--shell"
    shell_option = true
    shell = arguments.shift? || raise ArgumentError.new("--shell requires an executable")
  when "--name"
    name = arguments.shift? || raise ArgumentError.new("--name requires a name")
  when "--cwd"
    cwd = arguments.shift? || raise ArgumentError.new("--cwd requires a directory")
  when "--help", "-h", "help"
    print_help
    exit
  when "--version", "-v", "version"
    puts VERSION
    exit
  when "--"
    command = arguments.dup
    arguments.clear
    break
  else
    raise ArgumentError.new("Unknown argument: #{argument}")
  end
end

raise ArgumentError.new("A program must follow --") if command.try(&.empty?)
raise ArgumentError.new("Use either --shell or -- PROGRAM [ARG...]") if command && shell_option

manager = Interms::Manager.new
begin
  if argv = command
    manager.add(name, command: argv, cwd: cwd)
  else
    manager.add(name, shell: shell, cwd: cwd)
  end
  Interms::Frontend.new(manager).run
rescue error
  STDERR.puts "interms: #{error.message}"
  exit 1
ensure
  manager.stop
end
