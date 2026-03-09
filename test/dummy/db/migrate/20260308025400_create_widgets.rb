# frozen_string_literal: true

class CreateWidgets < ActiveRecord::Migration[8.1]
  def change
    create_table :widgets do |t|
      t.text :name, null: false

      t.text :content, null: false

      t.timestamps
    end
  end
end
