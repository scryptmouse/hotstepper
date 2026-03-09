# frozen_string_literal: true

class CreateWidgetTopWhatsits < ActiveRecord::Migration[8.1]
  def change
    create_view :widget_top_whatsits
  end
end
