# frozen_string_literal: true

module Hotstepper
  module Testing
    class DoFor
      extend Hotstepper::Monadic::DoFor

      include Dry::Monads[:result]

      def do_method
        value = yield try_something!

        Success value
      end

      do_for! :do_method

      private

      def try_something! = Success("tried")
    end
  end
end
