# frozen_string_literal: true

module Hotstepper
  module Common
    # A container resolver that looks up keys in the `Hotstepper.config.common.container`.
    #
    # It does not memoize results, so it will work correctly in development mode / Rails reloading.
    #
    # @api private
    class Resolver < Dry::Container::Resolver
      def call(_, key)
        common_container = Hotstepper.config.common.container or raise MissingCommonContainerError

        common_container.resolve(key)
      end
    end

    # A container that will defer to whatever the current value of the `Hotstepper.config.common.container`
    # is at the time of resolution. This allows operations that include the `CallsOperation` mixin to call
    # operations from the host application's container, without needing to worry about how that container is set up.
    #
    # In development, this will allow the value to be automatically reset as the host application reloads.
    module Container
      extend Dry::Container::Mixin

      config.resolver = Resolver.new
    end

    # dry-auto_inject mixin for the common container.
    Deps = Dry::AutoInject(Container)

    # Common operation mixin for Rails applications.
    #
    # This is intended for allowing easy interop with the host Rails application, so long as it
    # hooks its container into `Hotstepper.config.common.container`. If the host application is
    # using dry-rails, this will automatically be set up by the engine.
    module CallsOperation
      extend ActiveSupport::Concern
      extend Hotstepper::Monadic::Decorators

      # Calls an operation from the common container.
      #
      # @see Hotstepper::Common::Container
      # @param [String, Symbol] name
      # @param [Object] ... all other args will be passed onto the operation's `call` method
      # @return [Object] the return value of the operation's `call` method
      monadic_operation! def call_operation(name, ...)
        Hotstepper::Common::Container[name].(...)
      end
    end
  end
end
