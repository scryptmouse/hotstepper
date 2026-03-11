# frozen_string_literal: true

module Hotstepper
  # Enhance a module to act as a `Dry.Types` namespace with some extra
  # helper methods that build on what `dry-types` provides out of the box.
  #
  # @note Unlike `Dry.Types`, this should be `extended` rather than `included`.
  module Typespace
    include Dry.Types

    # @return [Module] A memoized version of the `Dry.Types` module, which
    #   is stored to avoid needing to compile a new set of types with every
    #   new typespace.
    CORE_TYPES = Dry.Types

    private_constant :CORE_TYPES

    # @api private
    module CommonTypes
      # @return [Dry::Types::Type(String)]
      Email = CORE_TYPES::String.constrained(email: true)

      # An interface type that matches anything that responds to `#call`.
      # @return [Dry::Types::Type(#call)]
      Operation = CORE_TYPES::Any.constrained(respond_to: :call)
    end

    include CommonTypes

    # @return [Dry::Types::Type(Pathname)]
    Pathname = Instance(Pathname).constructor do |input|
      case input
      when ::String then Pathname(input)
      when ::Pathname then input
      else
        input
      end
    end

    class << self
      # @return [void]
      def included(_mod)
        raise TypeError, "use #extend to apply Hotstepper::Types to a module"
      end

      # @return [void]
      # @!parse [ruby]
      #   # An interface type that matches anything that responds to `#call`.
      #   Operation = Dry::Types["any"].constrained(respond_to: :call)
      def extended(mod)
        mod.include CORE_TYPES
        mod.include CommonTypes
        mod.include ::Hotstepper::Patterns
      end
    end

    # Create a type that matches an exact class or one of its subclasses.
    #
    # @param [Class] kls
    # @return [Dry::Types::Sum::Constrained]
    def ClassOrSubclass(kls)
      unless kls.is_a?(::Module)
        raise ::ArgumentError, "Expected a class or module, got #{kls.inspect}"
      end

      is_klass = Class.constrained(eql: kls)

      is_klass | Implements(kls)
    end

    # Create a type that matches a class that includes a given module
    # @param [Class, Module] mod
    # @return [Dry::Types::Type]
    def Implements(mod) = Class.constrained(lt: mod)

    alias Inherits Implements

    # A type that can match a class, one of its subclasses, or an instance
    # of any of the former.
    #
    # @param [Class, Module] type
    # @return [Dry::Types::Sum::Constrained]
    def InstanceOrClass(type)
      unless type.is_a?(::Module)
        raise ::ArgumentError, "Expected a class or module, got #{type.inspect}"
      end

      instance = Instance(type)

      klass = ClassOrSubclass(type)

      instance | klass
    end

    # This type builder is helpful for avoiding circular dependencies as opposed
    # to using `Instance` directly, since it doesn't require the class to be defined at the time it's called.
    #
    # @param [String] instance_named
    # @return [Dry::Types::Constrained]
    def InstanceOf(instance_named) = Any.constrained(instance_named:)

    # @param [String] model_named
    # @return [Dry::Types::Constrained]
    def ModelInstance(model_named) = Instance(ActiveRecord::Base).constrained(model_named:)

    extend self
  end
end
