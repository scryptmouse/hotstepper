# frozen_string_literal: true

module Hotstepper
  module ArelExt
    # A module for encoding JSON values in Arel expressions with Postgres syntax.
    #
    # The syntax will not work in other databases, but it should not raise errors
    # unless actually passed to ActiveRecord.
    module JsonEncoding
      include BaseHelpers

      def arel_json_contains(attribute, **values)
        arel_infix "@>", arel_attrify(attribute), arel_cast(values.to_json, "jsonb")
      end

      def arel_json_has_key(attribute, key)
        arel_infix ??, arel_attrify(attribute), arel_quote(key)
      end

      def arel_json_get_path(attribute, *path_parts)
        raise "Must have at least one part" if path_parts.blank?

        arel_infix "#>", arel_attrify(attribute), arel_encode_text_array(*path_parts)
      end

      def arel_json_get_path_as_text(attribute, *path_parts)
        raise "Must have at least one part" if path_parts.blank?

        arel_infix "#>>", arel_attrify(attribute), arel_encode_text_array(*path_parts)
      end

      def arel_json_get(attribute, key)
        arel_infix "->", arel_attrify(attribute), arel_quote(key)
      end

      def arel_json_get_as_text(attribute, key)
        arel_infix "->>", arel_attrify(attribute), arel_quote(key)
      end

      def arel_json_cast_property(attribute, key, type)
        arel_cast(arel_json_get_as_text(attribute, key), type)
      end

      def arel_json_partial_update(attribute, **values)
        arel_infix "||", arel_attrify(attribute), arel_cast(values.to_json, "jsonb")
      end
    end
  end
end
