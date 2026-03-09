# frozen_string_literal: true

module Hotstepper
  module Models
    # Generic querying helpers that don't fit in elsewhere.
    module Querying
      extend ActiveSupport::Concern

      module ClassMethods
        # Sometimes we need to get a count on something that has aggregations,
        # `DISTINCT ON`, etc. This should handle most cases.
        # @param [Boolean] strip_order
        # @return [Integer]
        def count_from_subquery(strip_order: false)
          subquery = all

          subquery = subquery.reorder(nil) if strip_order

          unscoped.from(subquery).count
        end

        # @param [<ApplicationRecord>] records
        # @return [ActiveRecord::Relation<ApplicationRecord>]
        def limited_to(*records)
          flattened = records.flatten

          return all if flattened.blank?

          id = flattened.filter_map do |record|
            case record
            when self then record.id
            when ::Hotstepper::Support::Types::UUID, Hotstepper::Support::Types::Integer then record
            end
          end.uniq

          id.blank? ? none : where(id:)
        end

        # @param [Integer, nil] number of records to return, or nil to return a single record
        # @return [ApplicationRecord, ActiveRecord::Relation<ApplicationRecord>, nil]
        def sample(num = nil)
          randomized = reorder(Arel.sql("RANDOM()"))

          if num.is_a?(Integer) && num >= 1
            randomized.limit(num)
          else
            randomized.first
          end
        end

        alias scoped_sample sample
      end
    end
  end
end
