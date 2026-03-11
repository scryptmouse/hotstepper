# frozen_string_literal: true

module Hotstepper
  # Automatically generate `::Type`, `::List`, and `::Subclass` constants for any class (or module) that includes this.
  module Typing
    extend ActiveSupport::Concern

    included do
      hotstepper_typings!
    end

    module ClassMethods
      # @param [Class] subclass
      # @return [void]
      def inherited(subclass)
        super

        subclass.hotstepper_typings!
      end

      # Generate a configurable "map" type with a certain type of key.
      #
      # @param [Dry::Types::Type] key
      # @param [Symbol] on
      def map_type!(key: Hotstepper::Support::Types::Coercible::String, on: :Map)
        const_set on, Hotstepper::Support::Types::Hash.map(key, const_get(:Type))
      end

      protected

      # @return [void]
      def hotstepper_typings!
        type = Hotstepper::Support::Types.Instance(self)

        const_set :Type, type

        list = Hotstepper::Support::Types::Array.of(type)

        const_set :List, list

        subclass = Hotstepper::Support::Types.Implements(self)

        const_set :Subclass, subclass
      end
    end

    class << self
      # Allow our typing module to be applied to modules as well,
      # so we can more succinctly type interfaces.
      #
      # @param [Class, Module] base
      # @return [void]
      def extend_object(mod)
        # :nocov:
        raise TypeError, "use #include for classes" if mod.kind_of?(Class)

        # Already extended
        return false if mod.singleton_class < self

        # :nocov:

        super

        mod.extend const_get(:ClassMethods)
        mod.class_eval(&@_included_block)
      end
    end
  end
end
