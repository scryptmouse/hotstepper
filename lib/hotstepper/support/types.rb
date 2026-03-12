# frozen_string_literal: true

require_relative "../patterns"

module Hotstepper
  module Support
    # DRY.rb types used within this gem.
    #
    # @api private
    module Types
      extend Hotstepper::Typespace

      DatabaseConnectionClass = ClassOrSubclass(ActiveRecord::Base)

      ServiceClass = Class

      SimpleSortDirection = Coercible::String.default("asc").enum("asc", "desc").fallback("asc")

      StepName = Coercible::Symbol.constrained(format: Hotstepper::Patterns::STEP_NAME)

      UUID = String.constrained(any_uuid: true)

      UUIDList = Types::Array.of(Types::UUID)
    end
  end
end
