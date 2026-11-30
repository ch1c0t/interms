module MatchingMarkerPrefix
  private def matching_marker_prefix : Int32
    maximum = {@pending.bytesize, @prompt_marker.bytesize - 1, @exit_marker.bytesize - 1}.min
    maximum.downto(1) do |length|
      suffix = @pending.byte_slice(@pending.bytesize - length, length)
      return length if suffix == @prompt_marker.byte_slice(0, length)
      return length if suffix == @exit_marker.byte_slice(0, length)
    end
    0
  end
end
