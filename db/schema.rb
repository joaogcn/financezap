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

ActiveRecord::Schema[8.1].define(version: 2026_05_30_110000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "budgets", force: :cascade do |t|
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.decimal "limit_amount", precision: 12, scale: 2, null: false
    t.integer "month", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.integer "year", null: false
    t.index ["category_id"], name: "index_budgets_on_category_id"
    t.index ["user_id", "category_id", "month", "year"], name: "index_budgets_on_user_id_and_category_id_and_month_and_year", unique: true
    t.index ["user_id"], name: "index_budgets_on_user_id"
  end

  create_table "categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_categories_on_name", unique: true
  end

  create_table "expenses", force: :cascade do |t|
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.string "description", null: false
    t.date "expense_date", null: false
    t.string "external_message_id"
    t.string "message_remote_jid"
    t.string "message_sender_jid"
    t.text "raw_message"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.decimal "value", precision: 12, scale: 2, null: false
    t.bigint "whats_app_group_id", null: false
    t.index ["category_id"], name: "index_expenses_on_category_id"
    t.index ["expense_date"], name: "index_expenses_on_expense_date"
    t.index ["user_id"], name: "index_expenses_on_user_id"
    t.index ["whats_app_group_id", "external_message_id"], name: "index_expenses_on_whats_app_group_id_and_external_message_id"
    t.index ["whats_app_group_id"], name: "index_expenses_on_whats_app_group_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "phone_number", null: false
    t.datetime "updated_at", null: false
    t.index ["phone_number"], name: "index_users_on_phone_number", unique: true
  end

  create_table "whats_app_groups", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "group_identifier", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["group_identifier"], name: "index_whats_app_groups_on_group_identifier", unique: true
  end

  add_foreign_key "budgets", "categories"
  add_foreign_key "budgets", "users"
  add_foreign_key "expenses", "categories"
  add_foreign_key "expenses", "users"
  add_foreign_key "expenses", "whats_app_groups"
end
