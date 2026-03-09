# frozen_string_literal: true

module Hotstepper
  module Steps
    # @api private
    class Implementation < AbstractModule
      def initialize(...)
        super

        @wrapper = Hotstepper::Steps::Wrapper.new(step)
        @watcher = Hotstepper::Steps::Watcher.new(step)

        define_methods!
      end

      def included(base)
        super

        base.include Dry::Monads::Do.for(step_name)
        base.define_model_callbacks step_name
        base.extend @watcher
        base.prepend @wrapper
      end

      private

      # @return [void]
      def define_methods!
        class_eval <<~RUBY, __FILE__, __LINE__ + 1
        def #{step_name} = Dry::Monads.Success()

        def #{step_name}!
          __run_step__(#{step_name.inspect})
        end
        RUBY
      end
    end
  end
end
