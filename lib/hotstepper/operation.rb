# frozen_string_literal: true

module Hotstepper
  # @abstract
  #
  # A base class for defining an operation that takes its args
  # and provides them to a specific service.
  #
  # The operation is automatically set up to support dry-matcher result matching.
  #
  # It allows services to be dependency-injected with dry-rails / dry-system.
  class Operation
    extend Dry::Core::ClassAttributes

    defines :service_klass, type: Hotstepper::Support::Types::ServiceClass

    service_klass Hotstepper::Support::NullService

    # @return [Object] whatever the service class' call method returns,
    #   which is often a `Dry::Monads::Result` of some kind.
    def call(...) = self.class.service_klass.new(...).call

    class << self
      # @api private
      # @return [void]
      def set_up_matcher!
        include Dry::Matcher.for(:call, with: Dry::Matcher::ResultMatcher)
      end

      # @param [Class] klass
      # @param [Boolean] with_matcher whether to set up `Dry::Matcher::ResultMatcher`
      #   for fluent handling of the service's result.
      # @return [void]
      def wraps_service!(klass, with_matcher: false)
        service_klass klass

        set_up_matcher! if with_matcher
      end
    end
  end
end
