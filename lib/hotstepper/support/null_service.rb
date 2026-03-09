# frozen_string_literal: true

module Hotstepper
  module Support
    # @api private
    # @see Hotstepper::Operation
    class NullService
      include Dry::Monads[:result]

      # @return [Dry::Monads::Result]
      def call(*args, **kwargs) = Success()
    end
  end
end
