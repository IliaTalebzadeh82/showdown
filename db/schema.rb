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

ActiveRecord::Schema[8.0].define(version: 2026_12_04_000001) do
  create_table "estimates", force: :cascade do |t|
    t.integer "room_id", null: false
    t.string "story"
    t.string "points", null: false
    t.string "deck", null: false
    t.json "votes", default: {}, null: false
    t.integer "rounds", default: 1, null: false
    t.boolean "consensus", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["room_id"], name: "index_estimates_on_room_id"
  end

  create_table "participants", force: :cascade do |t|
    t.integer "room_id", null: false
    t.string "name", null: false
    t.string "vote"
    t.boolean "spectator", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "avatar"
    t.integer "online_count", default: 0, null: false
    t.index ["room_id", "name"], name: "index_participants_on_room_id_and_name", unique: true
    t.index ["room_id"], name: "index_participants_on_room_id"
  end

  create_table "rooms", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "deck", default: "fibonacci", null: false
    t.boolean "revealed", default: false, null: false
    t.integer "round", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "story"
    t.integer "voting_rounds", default: 1, null: false
    t.datetime "timer_ends_at"
    t.integer "facilitator_id"
    t.index ["facilitator_id"], name: "index_rooms_on_facilitator_id"
    t.index ["slug"], name: "index_rooms_on_slug", unique: true
  end

  add_foreign_key "estimates", "rooms", on_delete: :cascade
  add_foreign_key "participants", "rooms", on_delete: :cascade
  add_foreign_key "rooms", "participants", column: "facilitator_id", on_delete: :nullify
end
