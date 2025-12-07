class AddGeneratedWebsiteToSites < ActiveRecord::Migration[8.0]
  def change
    add_column :sites, :generated_html, :text
    add_column :sites, :generated_css, :text
    add_column :sites, :generated_full_page, :text
    add_column :sites, :website_generated_at, :datetime
    add_column :sites, :website_generated_by, :string
  end
end
