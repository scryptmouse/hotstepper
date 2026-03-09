# frozen_string_literal: true

module Hotstepper
  module ArelExt
    # A module for working with postgres' `ltree` extension in Arel.
    #
    # The syntax will not work in other databases, but it should not raise errors
    # unless actually passed to ActiveRecord.
    module LtreeEncoding
      include BaseHelpers

      # @param [Object] value
      # @return [Arel::Nodes::NamedFunction("CAST")]
      def arel_ltree(value) = arel_cast(value, "ltree")

      # @param [String, Arel::Attribute] left
      # @param [Object] right
      # @return [Arel::Nodes::InfixOperation]
      def arel_ltree_contains(left, right)
        arel_infix "@>", arel_attrify(left), arel_quote(right)
      end

      # @param [String, Arel::Attribute] left
      # @param [Object] right
      # @return [Arel::Nodes::InfixOperation]
      def arel_ltree_matches(left, right)
        arel_infix ?~, arel_attrify(left), arel_quote(right)
      end

      # @param [String, Arel::Attribute] attribute
      # @param [String, Array<String>, Hotstepper::ArelExt::Types::ManyArray] queries
      # @return [Arel::Nodes::InfixOperation]
      def arel_ltree_matches_any_query(attribute, *queries)
        arel_infix(??, arel_attrify(attribute), arel_encode_lquery_array(*queries))
      end

      # @param [String, Arel::Attribute] left
      # @param [String, Array<String>, Hotstepper::ArelExt::Types::ManyArray] right
      # @return [Arel::Nodes::InfixOperation]
      def arel_ltree_matches_one_or_any(left, right)
        case right
        when Hotstepper::ArelExt::Types::ManyArray
          arel_ltree_matches_any_query left, *right
        when Array
          arel_ltree_matches left, right.first
        else
          arel_ltree_matches left, right
        end
      end
    end
  end
end
