module SentinelFilterMethods
  include Initialize
  include Ready
  include Finished
  include Feed
  include Activate
  include DrainPending
  include TakePending
  include MatchingMarkerPrefix
  include RetainPossibleMarker
  include EmitSafePrefix
end
