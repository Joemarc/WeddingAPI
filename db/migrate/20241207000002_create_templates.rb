# frozen_string_literal: true

class CreateTemplates < ActiveRecord::Migration[8.0]
  def change
    create_table :templates do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.text :description
      t.string :thumbnail_url
      t.string :category # elegant, boheme, moderne, champetre, minimaliste
      t.boolean :is_premium, default: false

      t.jsonb :default_colors, default: {}
      t.jsonb :default_fonts, default: {}

      t.timestamps
    end

    add_index :templates, :slug, unique: true
    add_index :templates, :category
    add_index :templates, :is_premium
  end
end
