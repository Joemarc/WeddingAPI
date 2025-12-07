class UpdatePlansStructure < ActiveRecord::Migration[8.0]
  def change
    # Add guests limit to users
    add_column :users, :guests_limit, :integer, default: 50

    # Add feature flags to users (derived from plan, but stored for flexibility)
    add_column :users, :can_use_custom_domain, :boolean, default: false
    add_column :users, :can_use_gallery, :boolean, default: false
    add_column :users, :can_use_cash_fund, :boolean, default: false
    add_column :users, :show_watermark, :boolean, default: true
    add_column :users, :can_access_premium_templates, :boolean, default: false

    # B2B specific features
    add_column :users, :is_white_label, :boolean, default: false
    add_column :users, :has_priority_support, :boolean, default: false

    # Pro+ specific features (placeholder for future)
    add_column :users, :has_crm, :boolean, default: false
    add_column :users, :has_api_access, :boolean, default: false
    add_column :users, :has_team_collaboration, :boolean, default: false

    # Update existing users based on their current plan
    reversible do |dir|
      dir.up do
        # Update wedding planners (pro trial) to have pro features
        execute <<-SQL
          UPDATE users
          SET guests_limit = -1,
              can_use_custom_domain = true,
              can_use_gallery = true,
              can_use_cash_fund = true,
              show_watermark = false,
              can_access_premium_templates = true,
              is_white_label = true,
              has_priority_support = true
          WHERE role = 1
        SQL

        # Update couples with existing pro/business/enterprise plans
        execute <<-SQL
          UPDATE users
          SET guests_limit = -1,
              can_use_custom_domain = true,
              can_use_gallery = true,
              can_use_cash_fund = true,
              show_watermark = false,
              can_access_premium_templates = true
          WHERE plan IN ('pro', 'business', 'enterprise') AND role = 0
        SQL
      end
    end
  end
end
