# frozen_string_literal: true

module Hotstepper
  module Monadic
    # A concern that should be `extend`ed on classes to define monadic operations
    # on them. It is used to DRY up the definition of `!` methods for monadic
    # operations, matchers, and validatators.
    module Decorators
      ON_VALID_RESULT = proc {}

      private_constant :ON_VALID_RESULT

      # @param [Symbol] method_name
      # @param [Class] with a Dry::Matcher class
      # @return [void]
      def monadic_matcher!(method_name, with: Dry::Matcher::ResultMatcher)
        include Dry::Matcher.for(method_name, with:)

        monadic_operation!(method_name)
      end

      # @param [Symbol] method_name
      # @return [void]
      def monadic_operation!(method_name)
        class_eval <<~RUBY, __FILE__, __LINE__ + 1
          def #{method_name}!(...)
            #{method_name}(...).value!.then do |result|
              Dry::Monads::Unit == result ? nil : result
            end
          end
        RUBY
      end

      # @param [Symbol] method_name
      # @return [void]
      def monadic_validator!(method_name)
        class_eval <<~RUBY, __FILE__, __LINE__ + 1
          def #{method_name}!(...)
            enumerate_reasons = ->(reasons) do
              reasons.to_a.each do |reason|
                yield reason if block_given?
              end
            end

            #{method_name}(...).either(
              ON_VALID_RESULT,
              enumerate_reasons
            )
          end
        RUBY
      end

      class << self
        # @return [void]
        def included(base)
          raise "This module is meant to be extended, not included"
        end
      end
    end
  end
end
