# frozen_string_literal: true

class CreateEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :events do |t|
      t.references :site, null: false, foreign_key: true
      t.references :location, foreign_key: true

      t.string :name, null: false
      t.datetime :starts_at, null: false
      t.datetime :ends_at
      t.text :description
      t.string :dress_code
      t.integer :position, default: 0

      t.timestamps
    end

    add_index :events, :position
    add_index :events, :starts_at
  end
end
