# frozen_string_literal: true

module Hotstepper
  module Testing
    module Typing
      module Interface
        extend Hotstepper::Typing
      end

      class Foo
        include Hotstepper::Typing
        include Interface
      end

      class Bar < Foo; end
    end
  end
end
