# frozen_string_literal: true

module Hotstepper
  # Methods for working directly with SQL queries in operations and services.
  #
  # To use this module, include it in your ruby class and then call the `sql_*` methods
  # to execute SQL queries.
  # * The `compile_*` methods can be used to build SQL query strings
  #   from template strings
  # * The `with_*` methods can be used to conditionally format SQL templates based
  #   on the presence of their inputs
  module QueryBuilding
    extend ActiveSupport::Concern

    included do
      include Dry::Monads[:result]

      delegate :quote_column_name, to: :connection
    end

    # @param [<String>] parts
    # @return [void]
    def sql_select!(*parts)
      ApplicationRecord.uncached do
        connection.exec_query compile_query(*parts)
      end
    end

    alias sql_exec! sql_select!

    # @param [<String>] parts
    # @return [void]
    def sql_insert!(*parts)
      # We use exec_query instead of exec_insert,
      # because we want control over RETURNING
      connection.exec_query compile_query(*parts)
    ensure
      clear_query_cache!
    end

    # @param [<String>] parts
    # @return [Integer]
    def sql_update!(*parts)
      connection.exec_update compile_query(*parts)
    ensure
      clear_query_cache!
    end

    # @param [<String>] parts
    # @return [Integer]
    def sql_delete!(*parts)
      connection.exec_delete compile_query(*parts)
    ensure
      clear_query_cache!
    end

    # @param [Symbol] table_name
    # @return [Arel::Table]
    def arel_table_for(table_name) = Arel::Table.new(table_name)

    # @api private
    # @return [ActiveRecord::ConnectionAdapters::PostgreSQLAdapter]
    def connection = Hotstepper.config.db.connection_class.connection

    # Join components of a query with the separator value in `join_with`.
    #
    # @param [<String>] parts
    # @param [String] join_with
    # @param [Boolean] prefix
    # @return [String]
    def compile_query(*parts, join_with: " ", prefix_with: join_with, prefix: false)
      compiled = parts.flatten.compact_blank.join(join_with).strip

      return compiled unless prefix && compiled.present?

      "#{prefix_with.presence || join_with}#{compiled}"
    end

    # Join components of a query with ` AND `.
    #
    # @param [<String>] parts
    # @param [Boolean] prefix
    # @return [String]
    def compile_and(*parts, prefix: false, **options) = compile_query(*parts, **options, join_with: " AND ", prefix:)

    # Join components of a query with ` OR `.
    #
    # @param [<String>] parts
    # @param [Boolean] prefix
    # @return [String]
    def compile_or(*parts, prefix: false, **options) = compile_query(*parts, **options, join_with: " OR ", prefix:)

    # Provide the quoted model id as a formatting argument
    # to the `template`.
    #
    # @param [ApplicationRecord] model
    # @param [String] template
    # @return [String]
    def with_quoted_id_for(model, template)
      return "" if model.blank? || model.new_record? || model.destroyed?

      with_sql_template template, model.quoted_id
    end

    # @param [#to_s] prefix
    # @param [<String>, String] id_or_ids
    # @param [#to_s] column
    # @return [String]
    def with_quoted_id_or_ids_on(prefix, id_or_ids, column: :id)
      case id_or_ids
      when ::Hotstepper::Support::Types::UUIDList
        arel_table_for(prefix)[column].in(id_or_ids).to_sql
      when ::Hotstepper::Support::Types::UUID
        arel_table_for(prefix)[column].eq(id_or_ids).to_sql
      else
        ""
      end
    end

    # @param [String] template
    # @param [<Object>] values format values for `String#%`
    # @return [String]
    def with_sql_template(template, *values)
      formatted = template % values

      cleanup_query formatted
    end

    private

    # @param [String] sql
    # @return [String]
    def cleanup_query(sql)
      sql.strip_heredoc.squish
    end

    # @return [void]
    def clear_query_cache!
      connection.clear_query_cache
    end
  end
end
