# frozen_string_literal: true

class CreateCashFunds < ActiveRecord::Migration[8.0]
  def change
    create_table :cash_funds do |t|
      t.references :site, null: false, foreign_key: true

      t.string :title, default: "Notre cagnotte"
      t.text :description
      t.integer :goal_cents # In cents
      t.string :stripe_account_id # Stripe Connect

      t.timestamps
    end
  end
end
