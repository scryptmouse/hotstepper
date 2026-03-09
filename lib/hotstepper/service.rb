# frozen_string_literal: true

module Hotstepper
  # @abstract
  class Service
    extend ActiveModel::Callbacks
    extend Dry::Core::ClassAttributes
    extend Hotstepper::Monadic::DoFor

    include Dry::Core::Constants
    include Dry::Monads[:result, :maybe, :try]

    include Hotstepper::Common::CallsOperation

    defines :step_mapping, type: Hotstepper::Steps::Step::Map

    step_mapping EMPTY_HASH

    do_for! :call

    define_model_callbacks :execute

    # @return [Symbol]
    attr_reader :current_step

    def call
      # :nocov:
      raise NotImplementedError, "Subclasses of Hotstepper::Service must implement #call"
      # :nocov:
    end

    # @api private
    def inspect
      # :nocov:
      "#<#{self.class}>"
      # :nocov:
    end

    # @api private
    # @return [void]
    def __run_step__(step_name)
      @current_step = step_name

      run_callbacks step_name do
        Hotstepper::Monadic.to_result do
          __send__(step_name)
        end
      end
    ensure
      @current_step = nil
    end

    class << self
      # @param [Class] subclass
      # @return [void]
      def inherited(subclass)
        super

        subclass.include Dry::Monads::Do.for(:call)
      end

      # Defines a step on this service.
      # @param [Symbol] name
      # @return [Symbol]
      # @!macro [attach] step!
      #   @!method $1
      #     The actual business logic of the step method.
      #     @return [Dry::Monads::Result]
      #   @!method $1!
      #     A wrapper around {$1} that ensures its retval is monadic, runs callbacks,
      #     and sets the current step.
      #     @return [Dry::Monads::Result]
      def step!(name)
        step = Hotstepper::Steps::Step.new(name:)

        new_mapping = step_mapping.merge(step.name => step).freeze

        step_mapping new_mapping

        include step.implementation
      end
    end
  end
end
