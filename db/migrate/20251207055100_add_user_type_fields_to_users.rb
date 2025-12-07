class AddUserTypeFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    # B2B fields (wedding planners)
    add_column :users, :company_name, :string
    add_column :users, :phone, :string
    add_column :users, :website, :string
    add_column :users, :bio, :text

    # Plan and limits
    add_column :users, :plan, :string, default: "free"
    add_column :users, :sites_limit, :integer, default: 1
    add_column :users, :ai_generations_limit, :integer, default: 10
    add_column :users, :ai_generations_used, :integer, default: 0
    add_column :users, :storage_limit_mb, :integer, default: 100

    # Subscription
    add_column :users, :subscription_status, :string, default: "none"
    add_column :users, :subscription_ends_at, :datetime
    add_column :users, :trial_ends_at, :datetime
    # Note: stripe_customer_id already exists in users table from initial migration
    add_column :users, :stripe_subscription_id, :string

    # Indexes
    add_index :users, :plan
    # Note: stripe_customer_id index already exists from initial migration
  end
end
