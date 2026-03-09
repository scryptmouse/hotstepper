# frozen_string_literal: true

module Hotstepper
  module ArelExt
    # A module for encoding Postgres arrays in Arel expressions.
    #
    # It will cause errors when used with other databases, but only when the methods are called at runtime.
    module ArrayEncoding
      include BaseHelpers

      class << self
        def int_array
          @int_array ||= ActiveRecord::ConnectionAdapters::PostgreSQL::OID::Array.new(ActiveRecord::Type::Integer.new).freeze
        end

        def ltree_type
          @ltree_type ||= ActiveRecord::ConnectionAdapters::PostgreSQL::OID::SpecializedString.new(:ltree)
        end

        def ltree_array
          @ltree_array ||= ActiveRecord::ConnectionAdapters::PostgreSQL::OID::Array.new(ltree_type).freeze
        end

        def lquery_type
          @lquery_type ||= ActiveRecord::ConnectionAdapters::PostgreSQL::OID::SpecializedString.new(:lquery)
        end

        def lquery_array
          @lquery_array ||= ActiveRecord::ConnectionAdapters::PostgreSQL::OID::Array.new(lquery_type).freeze
        end

        def text_array
          @text_array ||= ActiveRecord::ConnectionAdapters::PostgreSQL::OID::Array.new(ActiveRecord::Type::Text.new).freeze
        end
      end

      def arel_encode_enum_array(*elements, enum_type:)
        arel_cast(arel_quote(Hotstepper::ArelExt::ArrayEncoding.lquery_array.serialize(elements.flatten)), "#{enum_type}[]")
      end

      def arel_encode_int_array(*elements)
        arel_cast(arel_quote(Hotstepper::ArelExt::ArrayEncoding.int_array.serialize(elements.flatten)), "int[]")
      end

      def arel_encode_lquery_array(*elements)
        arel_cast(arel_quote(Hotstepper::ArelExt::ArrayEncoding.lquery_array.serialize(elements.flatten)), "lquery[]")
      end

      # @return [Arel::Nodes::Quoted]
      def arel_encode_ltree_array(*elements)
        arel_cast(arel_quote(Hotstepper::ArelExt::ArrayEncoding.ltree_array.serialize(elements.flatten)), "ltree[]")
      end

      # @return [Arel::Nodes::Quoted]
      def arel_encode_text_array(*elements)
        arel_cast(arel_quote(Hotstepper::ArelExt::ArrayEncoding.text_array.serialize(elements.flatten)), "text[]")
      end

      def arel_value_in_array(value, array)
        any_array = arel_named_fn("ANY", arel_quote(array))

        arel_quote(value).eq(any_array)
      end
    end
  end
end
