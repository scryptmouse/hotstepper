# frozen_string_literal: true

module Hotstepper
  module Models
    # A concern for a view-backed model.
    #
    # @see Hotstepper::Models::MaterializedView
    module View
      extend ActiveSupport::Concern

      def readonly? = true
    end
  end
end
