# frozen_string_literal: true

class WidgetTag < ApplicationRecord
  include Hotstepper::Models::View

  self.primary_key = :widget_id

  belongs_to_readonly :widget, inverse_of: :widget_tags

  scope :by_tag_name, ->(*names) { where(tag_name: names.flatten) }
end
