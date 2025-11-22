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

ActiveRecord::Schema[7.2].define(version: 2025_11_22_105504) do
  create_table "game_messages", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "user_id", null: false
    t.text "content"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id"], name: "index_game_messages_on_game_id"
    t.index ["user_id"], name: "index_game_messages_on_user_id"
  end

  create_table "game_participants", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "user_id", null: false
    t.boolean "is_guesser", default: true
    t.integer "score", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id", "user_id"], name: "index_game_participants_on_game_id_and_user_id", unique: true
    t.index ["game_id"], name: "index_game_participants_on_game_id"
    t.index ["user_id"], name: "index_game_participants_on_user_id"
  end

  create_table "games", force: :cascade do |t|
    t.string "status", default: "waiting"
    t.string "word"
    t.string "difficulty"
    t.string "category"
    t.integer "max_wrong_guesses", default: 6
    t.integer "wrong_guesses_count", default: 0
    t.integer "creator_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["creator_id"], name: "index_games_on_creator_id"
    t.index ["status"], name: "index_games_on_status"
  end

  create_table "guesses", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "user_id", null: false
    t.string "letter"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id", "letter"], name: "index_guesses_on_game_id_and_letter", unique: true
    t.index ["game_id"], name: "index_guesses_on_game_id"
    t.index ["user_id"], name: "index_guesses_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "game_messages", "games"
  add_foreign_key "game_messages", "users"
  add_foreign_key "game_participants", "games"
  add_foreign_key "game_participants", "users"
  add_foreign_key "games", "users", column: "creator_id"
  add_foreign_key "guesses", "games"
  add_foreign_key "guesses", "users"
end
