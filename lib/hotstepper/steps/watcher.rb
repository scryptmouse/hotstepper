# frozen_string_literal: true

module Hotstepper
  module Steps
    # A module that is included into the step class to apply the `Dry::Monads::Do`
    # mixin onto it whenever the class is subclassed.
    #
    # @api private
    class Watcher < Hotstepper::Steps::AbstractModule
      def initialize(...)
        super

        class_eval <<~RUBY, __FILE__, __LINE__ + 1
        def inherited(subclass)
          super

          subclass.do_for! #{step_name.inspect}
        end
        RUBY
      end
    end
  end
end
