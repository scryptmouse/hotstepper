# frozen_string_literal: true

module Testing
  # @see Testing::CallbacksTester
  # @!method call
  #   @return [Dry::Monads::Result]
  class TestCallbacks < Hotstepper::Operation
    wraps_service! ::Testing::CallbacksTester
  end
end
