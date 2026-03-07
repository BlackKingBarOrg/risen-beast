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

ActiveRecord::Schema[8.0].define(version: 2026_03_07_201016) do
  create_table "forums", force: :cascade do |t|
    t.integer "site_id"
    t.string "name"
    t.string "description"
    t.integer "topics_count", default: 0
    t.integer "posts_count", default: 0
    t.integer "position", default: 0
    t.text "description_html"
    t.string "state", default: "public"
    t.string "permalink"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.index ["position", "site_id"], name: "index_forums_on_position_and_site_id"
    t.index ["site_id", "permalink"], name: "index_forums_on_site_id_and_permalink"
    t.index ["slug"], name: "index_forums_on_slug", unique: true
  end

  create_table "moderatorships", force: :cascade do |t|
    t.integer "forum_id"
    t.integer "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "monitorships", force: :cascade do |t|
    t.integer "user_id"
    t.integer "topic_id"
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "posts", force: :cascade do |t|
    t.integer "user_id"
    t.integer "topic_id"
    t.text "body"
    t.integer "forum_id"
    t.text "body_html"
    t.integer "site_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at", "forum_id"], name: "index_posts_on_forum_id"
    t.index ["created_at", "topic_id"], name: "index_posts_on_topic_id"
    t.index ["created_at", "user_id"], name: "index_posts_on_user_id"
  end

  create_table "sites", force: :cascade do |t|
    t.string "name"
    t.string "host"
    t.integer "topics_count", default: 0
    t.integer "users_count", default: 0
    t.integer "posts_count", default: 0
    t.text "description"
    t.text "tagline"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "topics", force: :cascade do |t|
    t.integer "forum_id"
    t.integer "user_id"
    t.string "title"
    t.integer "hits", default: 0
    t.integer "sticky", default: 0
    t.integer "posts_count", default: 0
    t.boolean "locked", default: false
    t.integer "last_post_id"
    t.datetime "last_updated_at"
    t.integer "last_user_id"
    t.integer "site_id"
    t.string "permalink"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.index ["forum_id", "permalink"], name: "index_topics_on_forum_id_and_permalink"
    t.index ["forum_id", "slug"], name: "index_topics_on_forum_id_and_slug", unique: true
    t.index ["last_updated_at", "forum_id"], name: "index_topics_on_forum_id_and_last_updated_at"
    t.index ["sticky", "last_updated_at", "forum_id"], name: "index_topics_on_sticky_and_last_updated_at"
  end

  create_table "users", force: :cascade do |t|
    t.string "login"
    t.string "email"
    t.string "password_digest"
    t.string "remember_token"
    t.datetime "remember_token_expires_at"
    t.string "activation_code", limit: 40
    t.datetime "activated_at"
    t.string "state", default: "passive"
    t.datetime "deleted_at"
    t.boolean "admin", default: false
    t.integer "site_id"
    t.datetime "last_login_at"
    t.text "bio_html"
    t.datetime "last_seen_at"
    t.string "website"
    t.integer "posts_count", default: 0
    t.string "bio"
    t.string "display_name"
    t.string "permalink"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.index ["last_seen_at"], name: "index_users_on_last_seen_at"
    t.index ["site_id", "permalink"], name: "index_site_users_on_permalink"
    t.index ["site_id", "posts_count"], name: "index_site_users_on_posts_count"
    t.index ["site_id", "slug"], name: "index_users_on_site_id_and_slug", unique: true
  end
end
