# frozen_string_literal: true

module Hotstepper
  module ArelExt
    # Base helpers for building Arel expressions.
    module BaseHelpers
      # @param [Symbol, String] field
      # @param [String] value
      # @return [Arel::Nodes::Matches] an Arel expression that matches the field to the value with a `LIKE`
      #   query, with the value wrapped in `%` wildcards and with any `%` or `_` characters in the value escaped.
      def arel_text_contains(field, value) = arel_table[field].matches("%#{escape_ilike_needle(value)}%")

      # @param [String] needle
      # @return [String] the needle with `%` and `_` characters escaped for use in a `LIKE` or `ILIKE` query.
      def escape_ilike_needle(needle) = needle.gsub("%", "\\%").gsub("_", "\\_")

      # @param [Object] left
      # @param [Object] right
      # @return [Arel::Nodes::As]
      def arel_as(left, right) = Arel::Nodes::As.new(left, right)

      # @param [Object] expr
      # @param [String, nil] cast_to if provided, the SQL type to cast the expression to
      # @return [Arel::Nodes::Case]
      # @return [Arel::Nodes::NamedFunction("CAST")] when a `cast_to` expression is provided
      def arel_case(expr = nil, cast_to: nil, &block)
        statement = Arel::Nodes::Case.new(expr).tap(&block)

        if cast_to.present?
          arel_cast(statement, cast_to)
        else
          statement
        end
      end

      # @param [Object] value
      # @param [String] type the SQL type to cast to, e.g. "int", "text", "ltree"
      # @return [Arel::Nodes::NamedFunction("CAST")]
      def arel_cast(value, type) = arel_named_fn("CAST", arel_as(arel_quote(value), arel_literal(type)))

      # @param [Array] exprs
      # @return [Arel::Nodes::NamedFunction("COALESCE")]
      def arel_coalesce(*exprs) = arel_named_fn("COALESCE", *exprs)

      # A helper for building a case expression that works like if/else.
      #
      # @param [Object] boolean_expr an expression that evaluates to a boolean value
      # @param [Object] truthy_expr the value to return if the boolean expression is true
      # @param [Object] falsey_expr the value to return if the boolean expression is false
      # @return [Arel::Nodes::Case]
      def arel_if_else(boolean_expr, truthy_expr, falsey_expr)
        arel_case do |stmt|
          stmt.when(arel_quote(boolean_expr)).then(arel_quote(truthy_expr))

          stmt.else(arel_quote(falsey_expr))
        end
      end

      # @param [String] operator
      # @param [Object] left
      # @param [Object] right
      # @return [Arel::Nodes::InfixOperation]
      def arel_infix(operator, left, right) = Arel::Nodes::InfixOperation.new(operator, left, right)

      # Encode a raw SQL string as an Arel node.
      #
      # @note Don't use with untrusted input!
      # @param [String] value
      # @return [Arel::Nodes::SqlLiteral]
      def arel_literal(value) = Arel.sql(value)

      # @param [String] name
      # @param [Array] args
      # @return [Arel::Nodes::NamedFunction]
      def arel_named_fn(name, *args)
        quoted_args = args.map { arel_quote(_1) }

        Arel::Nodes::NamedFunction.new name, quoted_args
      end

      # @param [Arel::Nodes::Node] expression
      # @return [Arel::Nodes::Not]
      def arel_not(expression) = Arel::Nodes::Not.new expression

      # @param [Object] arg
      # @return [Arel::Nodes::Quoted] if arg is not already an Arel node
      # @return [Arel::Nodes::Node] if arg is already an Arel node
      def arel_quote(arg)
        return arg if arg.kind_of?(Arel::Nodes::Node)

        Arel::Nodes.build_quoted arg
      end

      # @see #arel_expr_in_query
      # @param [Symbol] attr (see #arel_attrify)
      # @param [#to_sql, #to_s] query
      # @return [Arel::Nodes::In]
      def arel_attr_in_query(attr, query) = arel_expr_in_query arel_attrify(attr), query

      # @param [#in] expr
      # @param [#to_sql, #to_s] query
      # @return [Arel::Nodes::In]
      def arel_expr_in_query(expr, query)
        wrapped_query = arel_quote_query query

        expr.in(wrapped_query)
      end

      # @param [#to_sql] query
      # @return [Arel::Nodes::SqlLiteral]
      def arel_quote_query(query)
        case query
        when Hotstepper::ArelExt::Types::ToSQL then arel_literal query.to_sql
        when String then arel_literal query
        else
          # :nocov:
          raise TypeError, "cannot quote query #{query.inspect}"
          # :nocov:
        end
      end

      # @param [Arel::Nodes::Node] value
      # @return [Arel::Nodes::Grouping]
      def arel_grouped(value) = Arel::Nodes::Grouping.new(value)

      alias arel_grouping arel_grouped

      # @param [Arel::OrderPredications] expression
      # @param ["asc", "desc"] dir
      # @param ["first", "last", nil] nulls
      # @return [Arel::Nodes::Ordering]
      def arel_apply_order_to(expression, dir, nulls: nil)
        direction = Hotstepper::ArelExt::Types::SortDir[dir]

        nulls_value = Hotstepper::ArelExt::Types::NullsDir[nulls || direction]

        if direction == "desc"
          expression.desc
        else
          expression.asc
        end.then do |ordered|
          if nulls_value == "first"
            ordered.nulls_first
          else
            ordered.nulls_last
          end
        end
      end

      # Makes a more legible series of AND conditions.
      # @return [Arel::Nodes::Grouping(Arel::Nodes::And)]
      def arel_and_expressions(*expressions)
        expressions.flatten!

        return block_given? ? yield(expressions[0]) : expressions[0] if expressions.one?

        expressions.reduce do |grouping, expression|
          expression = yield expression if block_given?

          next grouping if expression.blank?

          if grouping.kind_of?(Arel::Nodes::Grouping)
            grouping.expr.and(expression)
          else
            # First expression
            grouping = yield grouping if block_given?

            grouping.and(expression)
          end
        end
      end

      # Makes a more legible series of OR conditions.
      # @return [Arel::Nodes::Grouping(Arel::Nodes::Or)]
      def arel_or_expressions(*expressions)
        expressions.flatten!

        return block_given? ? yield(expressions[0]) : expressions[0] if expressions.one?

        expressions.reduce do |grouping, expression|
          expression = yield expression if block_given?

          next grouping if expression.blank?

          if grouping.kind_of?(Arel::Nodes::Grouping)
            grouping.expr.or(expression)
          else
            # First expression
            grouping = yield grouping if block_given?

            grouping.or(expression)
          end
        end
      end

      # @param [String, Symbol, Arel::Attributes::Attribute, Arel::Nodes::SqlLiteral, Arel::Expresions, Arel::Node] attribute
      # @return [Arel::Attributes::Attribute]
      # @return [Arel::Nodes::SqlLiteral]
      # @return [Arel::Node]
      def arel_attrify(attribute)
        case attribute
        when Arel::Attributes::Attribute, Arel::Nodes::SqlLiteral, Arel::Expressions, Arel::Nodes::Node
          attribute
        when arel_column_matcher
          arel_table[attribute]
        when /\A[^.\s]+\.[^.\s]+/
          arel_literal attribute
        else
          raise TypeError, "Don't know how to turn #{attribute} into an Arel::Attribute"
        end
      end

      # @!scope private
      # @return [Regexp]
      def arel_column_matcher
        @arel_column_matcher ||= /\A#{Regexp.union(column_names)}\z/
      end
    end
  end
end
