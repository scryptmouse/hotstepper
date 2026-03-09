# frozen_string_literal: true

module Hotstepper
  module Models
    # A concern that is included on `ActiveRecord::Base` models.
    module Model
      extend ActiveSupport::Concern

      include AssociationHelpers
      include ChecksBeforeDestruction
      include IdQuoting
      include LazyOrdering
      include LimitToOne
      include LookupHelpers
      include Querying
      include WhereMatches
      include Hotstepper::Common::CallsOperation

      included do
        extend Hotstepper::ArelExt::Helpers
        extend Hotstepper::Monadic::Decorators
      end

      module ClassMethods
        # @api private
        # @note Only used for tests
        def default_factory
          # :nocov:
          model_name.i18n_key
          # :nocov:
        end

        # @return [void]
        def with_timestamp_scopes!
          include TimestampScopes
        end
      end
    end
  end
end
