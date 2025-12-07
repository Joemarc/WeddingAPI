# frozen_string_literal: true

class CreateFaqs < ActiveRecord::Migration[8.0]
  def change
    create_table :faqs do |t|
      t.references :site, null: false, foreign_key: true

      t.string :question, null: false
      t.text :answer, null: false
      t.integer :position, default: 0

      t.timestamps
    end

    add_index :faqs, :position
  end
end
