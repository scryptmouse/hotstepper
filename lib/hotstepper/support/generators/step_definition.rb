# frozen_string_literal: true

module Hotstepper
  module Support
    module Generators
      class StepDefinition < Hotstepper::Struct
        include ActiveModel::Validations

        PARSE_PATTERN = /\A(?<name>.+?)(?<is_abstract>\?|:abstract)?\z/

        attribute :name, Hotstepper::Support::Types::Coercible::Symbol
        attribute :abstract, Hotstepper::Support::Types::Bool.default(false)
        attribute :index, Hotstepper::Support::Types::Integer.default(0)

        validates :name, presence: true, format: { with: Hotstepper::Patterns::STEP_NAME }

        alias abstract? abstract

        def name! = "#{name}!"

        class << self
          # @param [String] input
          # @return [StepDefinition]
          def parse(input, index: 0)
            match = PARSE_PATTERN.match(input)

            unless match
              raise ArgumentError, "Invalid step definition: #{input.inspect}"
            end

            new(
              index:,
              name: match[:name],
              abstract: match[:is_abstract].present?
            )
          end

          # @param [<String>] inputs
          # @return [<StepDefinition>]
          def parse_many(inputs) = inputs.map.with_index { |input, index| parse(input, index:) }
        end
      end
    end
  end
end
