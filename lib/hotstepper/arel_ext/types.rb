# frozen_string_literal: true

module Hotstepper
  module ArelExt
    # A module for custom types used when matching Arel expressions.
    module Types
      extend Hotstepper::Typespace

      # @return [Array] An array of at least two elements of any type.
      ManyArray = Array.of(Any).constrained(min_size: 2)

      # @return [Dry::Types::Type(String)]
      NullsDir = Coercible::String.fallback("last").enum("last", "first").constructor do |raw|
        value = raw.to_s.downcase

        case value
        when "asc" then "last"
        when "desc" then "first"
        else
          value
        end
      end

      SortDir = Coercible::String.fallback("asc").enum("asc", "desc").constructor do |value|
        value.to_s.downcase
      end

      ToSQL = Interface(:to_sql)

      ValueSelectCasts = Hash.map(Coercible::Symbol, Coercible::Symbol)

      ValueSelectValue = Hash.map(Coercible::Symbol, Any).constrained(min_size: 1)

      ValueSelectValues = Array.of(ValueSelectValue)
    end
  end
end
