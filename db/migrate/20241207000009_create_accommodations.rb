# frozen_string_literal: true

class CreateAccommodations < ActiveRecord::Migration[8.0]
  def change
    create_table :accommodations do |t|
      t.references :site, null: false, foreign_key: true

      t.string :name, null: false
      t.string :address
      t.string :website
      t.string :phone
      t.string :price_range
      t.text :description
      t.string :image_url
      t.string :promo_code
      t.integer :position, default: 0

      t.timestamps
    end

    add_index :accommodations, :position
  end
end
