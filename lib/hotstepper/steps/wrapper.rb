# frozen_string_literal: true

module Hotstepper
  module Steps
    # A module that is prepended into the step class to watch for overrides
    #
    # @api private
    class Wrapper < Hotstepper::Steps::AbstractModule
      def prepended(base)
        super

        Dry::Monads::Do.wrap_method(self, step_name, :public)
      end
    end
  end
end
