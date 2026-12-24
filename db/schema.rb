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

ActiveRecord::Schema[8.0].define(version: 2026_11_29_160308) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.decimal "weight", precision: 4, scale: 1
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "target_water_intake", default: 2000, null: false
    t.time "notification_time"
    t.boolean "terms_of_service", default: false, null: false
    t.time "wake_up_time", default: "2000-01-01 21:00:00"
    t.time "breakfast_time", default: "2000-01-01 23:00:00"
    t.time "morning_time", default: "2000-01-01 01:00:00"
    t.time "lunch_time", default: "2000-01-01 03:00:00"
    t.time "afternoon_time", default: "2000-01-01 06:00:00"
    t.time "bath_time", default: "2000-01-01 08:00:00"
    t.time "dinner_time", default: "2000-01-01 10:00:00"
    t.time "bedtime", default: "2000-01-01 12:00:00"
    t.boolean "wake_up_enabled", default: true
    t.boolean "breakfast_enabled", default: true
    t.boolean "morning_enabled", default: true
    t.boolean "lunch_enabled", default: true
    t.boolean "afternoon_enabled", default: true
    t.boolean "bath_enabled", default: true
    t.boolean "dinner_enabled", default: true
    t.boolean "bedtime_enabled", default: true
    t.boolean "notification_times_confirmed", default: false, null: false
    t.string "token"
    t.datetime "token_expires_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["token"], name: "index_users_on_token", unique: true
  end

  create_table "water_intakes", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "recorded_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "time_slot"
    t.integer "amount_ml"
    t.index ["user_id"], name: "index_water_intakes_on_user_id"
  end

  add_foreign_key "water_intakes", "users"
end
