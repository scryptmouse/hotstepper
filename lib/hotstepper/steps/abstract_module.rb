# frozen_string_literal: true

module Hotstepper
  module Steps
    # @api private
    # @abstract
    class AbstractModule < Module
      include Dry::Initializer[undefined: false].define -> do
        param :step, Hotstepper::Steps::Step::Type
      end

      delegate :name, to: :step, prefix: true

      def inspect
        # :nocov:
        "#{self.class}[#{step_name.inspect}]"
        # :nocov:
      end
    end
  end
end
