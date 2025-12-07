# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_12_07_093935) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accommodations", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.string "name", null: false
    t.string "address"
    t.string "website"
    t.string "phone"
    t.string "price_range"
    t.text "description"
    t.string "image_url"
    t.string "promo_code"
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["position"], name: "index_accommodations_on_position"
    t.index ["site_id"], name: "index_accommodations_on_site_id"
  end

  create_table "ai_conversations", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.bigint "user_id", null: false
    t.string "role", null: false
    t.text "content", null: false
    t.string "target_field"
    t.jsonb "metadata", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["site_id", "created_at"], name: "index_ai_conversations_on_site_id_and_created_at"
    t.index ["site_id"], name: "index_ai_conversations_on_site_id"
    t.index ["user_id"], name: "index_ai_conversations_on_user_id"
  end

  create_table "cash_funds", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.string "title", default: "Notre cagnotte"
    t.text "description"
    t.integer "goal_cents"
    t.string "stripe_account_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["site_id"], name: "index_cash_funds_on_site_id"
  end

  create_table "contributions", force: :cascade do |t|
    t.bigint "cash_fund_id", null: false
    t.integer "amount_cents", null: false
    t.string "guest_name", null: false
    t.string "guest_email"
    t.text "message"
    t.string "stripe_payment_id"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cash_fund_id"], name: "index_contributions_on_cash_fund_id"
    t.index ["status"], name: "index_contributions_on_status"
    t.index ["stripe_payment_id"], name: "index_contributions_on_stripe_payment_id", unique: true
  end

  create_table "events", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.bigint "location_id"
    t.string "name", null: false
    t.datetime "starts_at", null: false
    t.datetime "ends_at"
    t.text "description"
    t.string "dress_code"
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["location_id"], name: "index_events_on_location_id"
    t.index ["position"], name: "index_events_on_position"
    t.index ["site_id"], name: "index_events_on_site_id"
    t.index ["starts_at"], name: "index_events_on_starts_at"
  end

  create_table "faqs", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.string "question", null: false
    t.text "answer", null: false
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["position"], name: "index_faqs_on_position"
    t.index ["site_id"], name: "index_faqs_on_site_id"
  end

  create_table "gallery_images", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.string "url", null: false
    t.string "caption"
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["position"], name: "index_gallery_images_on_position"
    t.index ["site_id"], name: "index_gallery_images_on_site_id"
  end

  create_table "guest_groups", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["site_id", "name"], name: "index_guest_groups_on_site_id_and_name", unique: true
    t.index ["site_id"], name: "index_guest_groups_on_site_id"
  end

  create_table "guests", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.bigint "guest_group_id"
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "email"
    t.string "phone"
    t.integer "rsvp_status", default: 0, null: false
    t.datetime "rsvp_at"
    t.string "dietary_requirements"
    t.text "notes"
    t.boolean "plus_one_allowed", default: false
    t.string "plus_one_name"
    t.integer "table_number"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_guests_on_email"
    t.index ["first_name", "last_name"], name: "index_guests_on_first_name_and_last_name"
    t.index ["guest_group_id"], name: "index_guests_on_guest_group_id"
    t.index ["rsvp_status"], name: "index_guests_on_rsvp_status"
    t.index ["site_id"], name: "index_guests_on_site_id"
  end

  create_table "locations", force: :cascade do |t|
    t.bigint "site_id", null: false
    t.string "name", null: false
    t.integer "location_type", default: 0, null: false
    t.string "address", null: false
    t.string "city", null: false
    t.string "postal_code"
    t.string "country", default: "France"
    t.decimal "lat", precision: 10, scale: 6
    t.decimal "lng", precision: 10, scale: 6
    t.string "place_id"
    t.text "description"
    t.string "image_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["location_type"], name: "index_locations_on_location_type"
    t.index ["site_id"], name: "index_locations_on_site_id"
  end

  create_table "sites", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "template_id", null: false
    t.string "slug", null: false
    t.string "custom_domain"
    t.string "partner1_name", null: false
    t.string "partner2_name", null: false
    t.date "wedding_date", null: false
    t.string "wedding_time"
    t.text "story"
    t.text "message"
    t.jsonb "colors", default: {}
    t.jsonb "fonts", default: {}
    t.string "password_digest"
    t.boolean "is_published", default: false
    t.boolean "is_paid", default: false
    t.string "stripe_payment_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "generated_html"
    t.text "generated_css"
    t.text "generated_full_page"
    t.datetime "website_generated_at"
    t.string "website_generated_by"
    t.index ["custom_domain"], name: "index_sites_on_custom_domain", unique: true
    t.index ["is_paid"], name: "index_sites_on_is_paid"
    t.index ["is_published"], name: "index_sites_on_is_published"
    t.index ["slug"], name: "index_sites_on_slug", unique: true
    t.index ["template_id"], name: "index_sites_on_template_id"
    t.index ["user_id"], name: "index_sites_on_user_id"
    t.index ["wedding_date"], name: "index_sites_on_wedding_date"
  end

  create_table "templates", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.text "description"
    t.string "thumbnail_url"
    t.string "category"
    t.boolean "is_premium", default: false
    t.jsonb "default_colors", default: {}
    t.jsonb "default_fonts", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category"], name: "index_templates_on_category"
    t.index ["is_premium"], name: "index_templates_on_is_premium"
    t.index ["slug"], name: "index_templates_on_slug", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "failed_attempts", default: 0, null: false
    t.string "unlock_token"
    t.datetime "locked_at"
    t.string "name"
    t.string "avatar_url"
    t.integer "role", default: 0, null: false
    t.string "stripe_customer_id"
    t.string "jti", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "company_name"
    t.string "phone"
    t.string "website"
    t.text "bio"
    t.string "plan", default: "free"
    t.integer "sites_limit", default: 1
    t.integer "ai_generations_limit", default: 10
    t.integer "ai_generations_used", default: 0
    t.integer "storage_limit_mb", default: 100
    t.string "subscription_status", default: "none"
    t.datetime "subscription_ends_at"
    t.datetime "trial_ends_at"
    t.string "stripe_subscription_id"
    t.integer "guests_limit", default: 50
    t.boolean "can_use_custom_domain", default: false
    t.boolean "can_use_gallery", default: false
    t.boolean "can_use_cash_fund", default: false
    t.boolean "show_watermark", default: true
    t.boolean "can_access_premium_templates", default: false
    t.boolean "is_white_label", default: false
    t.boolean "has_priority_support", default: false
    t.boolean "has_crm", default: false
    t.boolean "has_api_access", default: false
    t.boolean "has_team_collaboration", default: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["jti"], name: "index_users_on_jti", unique: true
    t.index ["plan"], name: "index_users_on_plan"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["stripe_customer_id"], name: "index_users_on_stripe_customer_id", unique: true
    t.index ["unlock_token"], name: "index_users_on_unlock_token", unique: true
  end

  add_foreign_key "accommodations", "sites"
  add_foreign_key "ai_conversations", "sites"
  add_foreign_key "ai_conversations", "users"
  add_foreign_key "cash_funds", "sites"
  add_foreign_key "contributions", "cash_funds"
  add_foreign_key "events", "locations"
  add_foreign_key "events", "sites"
  add_foreign_key "faqs", "sites"
  add_foreign_key "gallery_images", "sites"
  add_foreign_key "guest_groups", "sites"
  add_foreign_key "guests", "guest_groups"
  add_foreign_key "guests", "sites"
  add_foreign_key "locations", "sites"
  add_foreign_key "sites", "templates"
  add_foreign_key "sites", "users"
end
