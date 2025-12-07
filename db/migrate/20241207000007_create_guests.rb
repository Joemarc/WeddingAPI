# frozen_string_literal: true

class CreateGuests < ActiveRecord::Migration[8.0]
  def change
    create_table :guests do |t|
      t.references :site, null: false, foreign_key: true
      t.references :guest_group, foreign_key: true

      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :email
      t.string :phone

      # RSVP
      t.integer :rsvp_status, default: 0, null: false # 0: pending, 1: confirmed, 2: declined, 3: maybe
      t.datetime :rsvp_at

      # Details
      t.string :dietary_requirements
      t.text :notes
      t.boolean :plus_one_allowed, default: false
      t.string :plus_one_name

      # Logistics
      t.integer :table_number

      t.timestamps
    end

    add_index :guests, :email
    add_index :guests, :rsvp_status
    add_index :guests, [ :first_name, :last_name ]
  end
end
