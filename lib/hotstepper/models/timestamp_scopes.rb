# frozen_string_literal: true

module Hotstepper
  module Models
    # @note Not automatically included in {Hotstepper::Models::Model},
    #   since not all models will have timestamps.
    module TimestampScopes
      extend ActiveSupport::Concern

      included do
        scope :in_recent_order, -> { order(created_at: :desc) }
        scope :in_oldest_order, -> { order(created_at: :asc) }
        scope :most_recently_updated, -> { order(updated_at: :desc) }
        scope :least_recently_updated, -> { order(updated_at: :asc) }
      end

      module ClassMethods
        # @return [ApplicationRecord, nil]
        def latest = in_recent_order.first

        # @return [ApplicationRecord, nil]
        def oldest = in_oldest_order.first
      end
    end
  end
end
