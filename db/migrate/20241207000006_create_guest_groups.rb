# frozen_string_literal: true

class CreateGuestGroups < ActiveRecord::Migration[8.0]
  def change
    create_table :guest_groups do |t|
      t.references :site, null: false, foreign_key: true
      t.string :name, null: false

      t.timestamps
    end

    add_index :guest_groups, [ :site_id, :name ], unique: true
  end
end
