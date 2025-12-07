# frozen_string_literal: true

class CreateGalleryImages < ActiveRecord::Migration[8.0]
  def change
    create_table :gallery_images do |t|
      t.references :site, null: false, foreign_key: true

      t.string :url, null: false
      t.string :caption
      t.integer :position, default: 0

      t.timestamps
    end

    add_index :gallery_images, :position
  end
end
