# frozen_string_literal: true

class CreateLocations < ActiveRecord::Migration[8.0]
  def change
    create_table :locations do |t|
      t.references :site, null: false, foreign_key: true

      t.string :name, null: false
      t.integer :location_type, default: 0, null: false # 0: ceremony, 1: reception, 2: both, 3: other
      t.string :address, null: false
      t.string :city, null: false
      t.string :postal_code
      t.string :country, default: "France"

      t.decimal :lat, precision: 10, scale: 6
      t.decimal :lng, precision: 10, scale: 6
      t.string :place_id # Google Maps

      t.text :description
      t.string :image_url

      t.timestamps
    end

    add_index :locations, :location_type
  end
end
