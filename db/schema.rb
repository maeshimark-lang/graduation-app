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

ActiveRecord::Schema[8.1].define(version: 2026_12_04_140000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "bookmarks", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "exercise_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exercise_id"], name: "index_bookmarks_on_exercise_id"
    t.index ["user_id", "exercise_id"], name: "index_bookmarks_on_user_id_and_exercise_id", unique: true
    t.index ["user_id"], name: "index_bookmarks_on_user_id"
  end

  create_table "exercises", force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.string "category", null: false
    t.jsonb "guide", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "difficulty", default: "初級", null: false
    t.index ["slug"], name: "index_exercises_on_slug", unique: true
  end

  create_table "saved_exercises", force: :cascade do |t|
    t.bigint "exercise_id", null: false
    t.string "owner_digest", limit: 64, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exercise_id"], name: "index_saved_exercises_on_exercise_id"
    t.index ["owner_digest", "exercise_id"], name: "index_saved_exercises_on_owner_digest_and_exercise_id", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "bookmarks", "exercises"
  add_foreign_key "bookmarks", "users"
  add_foreign_key "saved_exercises", "exercises"
end
