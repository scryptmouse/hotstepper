# frozen_string_literal: true

module Hotstepper
  module Models
    # A concern for a materialized view-backed model.
    #
    # @see Hotstepper::Models::View
    # @note It is intended to integrate with the Scenic gem.
    module MaterializedView
      extend ActiveSupport::Concern

      include Hotstepper::Models::View

      included do
        extend Dry::Core::ClassAttributes

        defines :refreshes_concurrently, type: Hotstepper::Support::Types::Bool

        refreshes_concurrently true
      end

      module ClassMethods
        # Checks whether the materialized view has been populated with data.
        def populated? = Scenic.database.populated?(table_name)

        # @return [void]
        def refresh!(concurrently: refreshes_concurrently, cascade: false)
          Scenic.database.refresh_materialized_view(table_name, concurrently:, cascade:)
        end

        # @api private
        # @return [void]
        def refreshes_concurrently!
          refreshes_concurrently true
        end
      end
    end
  end
end
