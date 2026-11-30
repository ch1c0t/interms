module RetainPossibleMarker
  private def retain_possible_marker : Nil
    take_pending(@pending.bytesize - matching_marker_prefix)
  end
end
