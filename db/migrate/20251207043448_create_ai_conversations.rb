class CreateAiConversations < ActiveRecord::Migration[8.0]
  def change
    create_table :ai_conversations do |t|
      t.references :site, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :role, null: false
      t.text :content, null: false
      t.string :target_field
      t.jsonb :metadata, default: {}

      t.timestamps
    end

    add_index :ai_conversations, [:site_id, :created_at]
  end
end
