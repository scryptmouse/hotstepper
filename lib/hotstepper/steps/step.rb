# frozen_string_literal: true

module Hotstepper
  module Steps
    # A step is a single unit of work in a service. It is defined as a method on the service.
    #
    # @api private
    class Step < Hotstepper::Struct
      include Dry::Core::Equalizer.new(:name)
      include Hotstepper::Typing

      map_type!(key: Hotstepper::Support::Types::Symbol)

      attribute :name, Hotstepper::Support::Types::StepName

      # @return [Hotstepper::Steps::Implementation]
      attr_reader :implementation

      def initialize(...)
        super

        @implementation = Hotstepper::Steps::Implementation.new(self)
      end
    end
  end
end
