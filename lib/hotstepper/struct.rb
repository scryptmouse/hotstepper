# frozen_string_literal: true

module Hotstepper
  # An opinionated dry-struct implementation that accepts stringified keys,
  # and will apply defaults when explicitly passed `nil`
  # on keys where applicable.
  #
  # @abstract
  # @see https://dry-rb.org/gems/dry-struct/main/
  class Struct < Dry::Struct
    transform_keys(&:to_sym)

    transform_types do |type|
      if type.default?
        type.constructor do |value|
          value.nil? ? Dry::Types::Undefined : value
        end
      else
        type
      end
    end

    # @param [Array<Symbol, String>] keys
    def slice(*keys)
      keys.flatten.index_with { public_send _1 }
    end

    alias deconstruct_keys slice
  end
end
