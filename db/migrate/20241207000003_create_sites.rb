# frozen_string_literal: true

class CreateSites < ActiveRecord::Migration[8.0]
  def change
    create_table :sites do |t|
      t.references :user, null: false, foreign_key: true
      t.references :template, null: false, foreign_key: true

      # Identifiers
      t.string :slug, null: false
      t.string :custom_domain

      # Couple info
      t.string :partner1_name, null: false
      t.string :partner2_name, null: false
      t.date :wedding_date, null: false
      t.string :wedding_time

      # Content
      t.text :story
      t.text :message

      # Design (JSON)
      t.jsonb :colors, default: {}
      t.jsonb :fonts, default: {}

      # Settings
      t.string :password_digest # bcrypt for site protection
      t.boolean :is_published, default: false
      t.boolean :is_paid, default: false

      # Stripe
      t.string :stripe_payment_id

      t.timestamps
    end

    add_index :sites, :slug, unique: true
    add_index :sites, :custom_domain, unique: true
    add_index :sites, :is_published
    add_index :sites, :is_paid
    add_index :sites, :wedding_date
  end
end
