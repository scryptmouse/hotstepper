# frozen_string_literal: true

module Hotstepper
  module ArelExt
    # Methods that specifically rely on Postgres syntax.
    module PostgresHelpers
      include BaseHelpers

      # @param [String, Symbol, Arel::Attributes::Attribute] column
      # @param [String] attribute
      # @return [Arel::Nodes::Grouping] an expression that accesses the given attribute of a Postgres composite type.
      def arel_composite_attr(column, attribute)
        composite = arel_grouping(arel_attrify(column))

        arel_literal("(%s.#{attribute})" % [composite.to_sql])
      end

      # @param [String, Symbol, Arel::Attributes::Attribute] attr_or_column
      # @param [String] input
      # @return [Arel::Nodes::Or(Arel::Nodes::InfixOperation("%"), Arel::Nodes::InfixOperation("%>"))] a condition that matches either the trigram similarity or the trigram match
      def arel_trigram_match(attr_or_column, input)
        attr = arel_attrify attr_or_column

        quoted = arel_quote input

        trigrams = arel_infix(?%, attr, quoted)

        similarity = arel_infix("%>", attr, quoted)

        trigrams.or(similarity)
      end
    end
  end
end
