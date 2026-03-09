# frozen_string_literal: true

module Hotstepper
  module Monadic
    module Coercion
      include Dry::Monads[:maybe, :result, :validated]

      # @api private
      NO_ARG = Object.new.freeze

      # @param [Object] input
      # @param [:maybe, :result, :validated] mode
      # @return [Dry::Monads::Maybe, Dry::Monads::Result, Dry::Monads::Validated]
      def call(input, mode:)
        case mode
        in :maybe
          coerce_to_maybe(input)
        in :result
          coerce_to_result(input)
        in :validated
          coerce_to_validated(input)
        else
          # :nocov:
          raise ArgumentError, "invalid mode #{mode.inspect}"
          # :nocov:
        end
      end

      # @param [Object] input
      # @yieldreturn [Object] the value to be converted to a monad (if necessary)
      # @return [Dry::Monads::Maybe, Dry::Monads::Result, Dry::Monads::Validated]
      def enforce(input = NO_ARG, mode:)
        if input.equal?(NO_ARG)
          # :nocov:
          raise ArgumentError, "no argument given and no block provided" unless block_given?
          # :nocov:

          return call(yield, mode:)
        end

        call(input, mode:)
      end

      def to_maybe(input = NO_ARG, &) = enforce(input, mode: :maybe, &)

      def to_result(input = NO_ARG, &) = enforce(input, mode: :result, &)

      def to_validated(input = NO_ARG, &) = enforce(input, mode: :validated, &)

      private

      # @param [Object] input
      # @return [Dry::Monads::Maybe]
      def coerce_to_maybe(input)
        return input if input.kind_of?(Dry::Monads::Maybe)

        input.to_monad.then do |monad|
          return monad if monad.kind_of?(Dry::Monads::Maybe)

          return coerce_to_maybe(monad) if monad != input
        end if input.respond_to?(:to_monad)

        input.to_maybe.then do |maybe|
          return maybe if maybe.kind_of?(Dry::Monads::Maybe)
        end if input.respond_to?(:to_maybe)

        Maybe(input)
      end

      # @param [Object] input
      # @return [Dry::Monads::Result]
      def coerce_to_result(input)
        return input if input.kind_of?(Dry::Monads::Result)

        input.to_monad.then do |monad|
          return monad if monad.kind_of?(Dry::Monads::Result)
          return coerce_to_result(monad) if monad != input
        end if input.respond_to?(:to_monad)

        input.to_result.then do |result|
          return result if result.kind_of?(Dry::Monads::Result)
        end if input.respond_to?(:to_result)

        Success input
      end

      # @param [Object] input
      # @return [Dry::Monads::Validated]
      def coerce_to_validated(input)
        return input if input.kind_of?(Dry::Monads::Validated)

        # Treat Nones as Invalids when coercing to Validated, since Validated doesn't have a concept of None.
        return Invalid(:none) if input.kind_of?(Dry::Monads::Maybe) && input.none?

        # Treat Somes as Valids when coercing to Validated, since Validated doesn't have a concept of Some.
        return Valid(input.value!) if input.kind_of?(Dry::Monads::Maybe) && input.some?

        input.to_monad.then do |monad|
          return monad if monad.kind_of?(Dry::Monads::Validated)
          return coerce_to_validated(monad) if monad != input
        end if input.respond_to?(:to_monad)

        input.to_validated.then do |validated|
          return validated if validated.kind_of?(Dry::Monads::Validated)
        end if input.respond_to?(:to_validated)

        Valid(input)
      end
    end
  end
end
