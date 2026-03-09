# frozen_string_literal: true

class CreateWidgetTags < ActiveRecord::Migration[8.1]
  def change
    create_view :widget_tags
  end
end
