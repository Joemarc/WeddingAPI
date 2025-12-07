# frozen_string_literal: true

class CreateContributions < ActiveRecord::Migration[8.0]
  def change
    create_table :contributions do |t|
      t.references :cash_fund, null: false, foreign_key: true

      t.integer :amount_cents, null: false
      t.string :guest_name, null: false
      t.string :guest_email
      t.text :message
      t.string :stripe_payment_id
      t.integer :status, default: 0, null: false # 0: pending, 1: completed, 2: failed, 3: refunded

      t.timestamps
    end

    add_index :contributions, :status
    add_index :contributions, :stripe_payment_id, unique: true
  end
end
