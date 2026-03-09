# frozen_string_literal: true

class Whatsit < ApplicationRecord
  belongs_to :widget, inverse_of: :whatsits

  has_one_readonly :whatsit_top_whatsit, inverse_of: :whatsit

  positioned on: :widget_id

  scope :in_global_order, -> { lazily_order(:position, :asc) }

  delegate_lookups! :name, to: :widget

  class << self
    # Sort by widget's name, then by position.
    # @note Just a dummy to test custom scopes for lazy ordering.
    def prepare_order_for_position = joins(:widget).merge(Widget.by_name_order)

    # @note Just a dummy to test custom column expressions for lazy ordering.
    # @return [Arel::Expressions]
    def position_order_expression(direction:) = arel_table[:position].public_send(direction)
  end
end
