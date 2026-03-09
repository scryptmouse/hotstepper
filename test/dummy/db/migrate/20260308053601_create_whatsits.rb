# frozen_string_literal: true

class CreateWhatsits < ActiveRecord::Migration[8.1]
  def change
    create_table :whatsits do |t|
      t.references :widget, null: false, foreign_key: true

      t.text :label, null: false

      t.integer :position, null: false

      t.timestamps
    end
  end
end
