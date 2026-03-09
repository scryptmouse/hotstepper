# frozen_string_literal: true

module Testing
  # @see Testing::Matcher
  # @!method call
  #   @return [Dry::Monads::Result]
  class Match < Hotstepper::Operation
    wraps_service! ::Testing::Matcher, with_matcher: true
  end
end
