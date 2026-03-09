# frozen_string_literal: true

module Hotstepper
  module Testing
    module Operations
      module ExampleHelpers
        extend RSpec::Matchers::DSL

        # @return [Dry::Monads::Result, Object]
        attr_reader :last_result

        # @return [Object]
        attr_reader :last_success

        # @return [Object]
        attr_reader :last_failure

        def expect_calling
          @last_result = operation.call

          expect(@last_result)
        ensure
          extract_last_result!
        end

        def expect_calling_with(...)
          @last_result = operation.call(...)

          expect(@last_result)
        ensure
          extract_last_result!
        end

        # @api private
        # @return [void]
        def extract_last_result!
          case @last_result
          in Dry::Monads::Success
            @last_success = @last_result.value!
            @last_failure = nil
          in Dry::Monads::Failure
            @last_success = nil
            @last_failure = @last_result.failure
          else
            @last_success = @last_failure = nil
          end
        end

        matcher :be_the_result_with do |*args, **kwargs|
          match do |actual|
            @expected = operation.call(*args, **kwargs)

            if @expected.success?
              values_match? @expected.value!, actual
            else
              false
            end
          end

          description do
            "be the result of calling #{operation.class.name}(#{inspect_args})"
          end

          define_method :inspect_args do
            [
              *inspect_value(args),
              inspect_value(kwargs)
            ].join(", ")
          end

          def inspect_value(value)
            case value
            when Array then value.map { |v| inspect_value v }
            when Hash then value.transform_values { |v| inspect_value v }
            when Hotstepper::Support::Types::Any.constrained(model: true)
              "Model(#{value.model_name}##{value.to_param.inspect})"
            when Hotstepper::Support::Types::Any.constrained(model_class: true)
              "ModelClass(#{value.model_name})"
            when String, Symbol then value.inspect
            else
              value
            end
          end
        end
      end
    end
  end
end
