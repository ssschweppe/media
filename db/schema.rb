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

ActiveRecord::Schema[8.1].define(version: 2026_12_20_161000) do
  create_table "analytics_events", force: :cascade do |t|
    t.integer "scenario_id", null: false
    t.integer "version"
    t.string "name", null: false
    t.string "session_key"
    t.json "params"
    t.datetime "occurred_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["scenario_id"], name: "index_analytics_events_on_scenario_id"
  end

  create_table "answers", force: :cascade do |t|
    t.integer "post_id", null: false
    t.integer "user_id"
    t.text "body", null: false
    t.string "status", default: "visible", null: false
    t.integer "reactions_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id"], name: "index_answers_on_post_id"
    t.index ["user_id"], name: "index_answers_on_user_id"
  end

  create_table "calc_settings", force: :cascade do |t|
    t.integer "scenario_id", null: false
    t.json "hours", default: {}, null: false
    t.integer "rate_min"
    t.integer "rate_max"
    t.integer "reserve_pct"
    t.integer "hosting_min"
    t.integer "hosting_max"
    t.integer "team_hours_per_week"
    t.decimal "budget_k", precision: 6, scale: 3
    t.integer "budget_step"
    t.boolean "verified", default: false, null: false
    t.string "telegram_url"
    t.string "feedback_email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["scenario_id"], name: "index_calc_settings_on_scenario_id", unique: true
  end

  create_table "case_block_marks", force: :cascade do |t|
    t.integer "case_detail_id", null: false
    t.integer "checklist_block_id", null: false
    t.string "mark_initial", default: "unknown", null: false
    t.string "mark_final", default: "unknown", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["case_detail_id", "checklist_block_id"], name: "idx_on_case_detail_id_checklist_block_id_fb5bb8aeb8", unique: true
    t.index ["case_detail_id"], name: "index_case_block_marks_on_case_detail_id"
    t.index ["checklist_block_id"], name: "index_case_block_marks_on_checklist_block_id"
  end

  create_table "case_details", force: :cascade do |t|
    t.integer "post_id", null: false
    t.string "source_url", null: false
    t.integer "budget_amount", null: false
    t.integer "budget_initial_amount"
    t.integer "duration_weeks"
    t.text "studio_changes"
    t.text "outcome"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id"], name: "index_case_details_on_post_id", unique: true
  end

  create_table "categories", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.text "description"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_categories_on_slug", unique: true
  end

  create_table "checklist_blocks", force: :cascade do |t|
    t.string "code", null: false
    t.integer "position", default: 0, null: false
    t.string "title", null: false
    t.text "hint"
    t.text "why_it_matters"
    t.text "question"
    t.string "level", default: "required", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "category_id"
    t.index ["category_id"], name: "index_checklist_blocks_on_category_id"
    t.index ["code"], name: "index_checklist_blocks_on_code", unique: true
  end

  create_table "collection_items", force: :cascade do |t|
    t.integer "collection_id", null: false
    t.string "item_type", null: false
    t.integer "item_id", null: false
    t.string "note"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["collection_id", "item_type", "item_id"], name: "index_collection_items_uniqueness", unique: true
    t.index ["collection_id"], name: "index_collection_items_on_collection_id"
    t.index ["item_type", "item_id"], name: "index_collection_items_on_item"
  end

  create_table "collections", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "title", null: false
    t.boolean "is_public", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_collections_on_user_id"
  end

  create_table "comments", force: :cascade do |t|
    t.integer "post_id", null: false
    t.integer "user_id"
    t.integer "parent_id"
    t.text "body", null: false
    t.string "status", default: "visible", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "reactions_count", default: 0, null: false
    t.index ["parent_id"], name: "index_comments_on_parent_id"
    t.index ["post_id"], name: "index_comments_on_post_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "editorial_changes", force: :cascade do |t|
    t.integer "post_id", null: false
    t.integer "user_id"
    t.string "event", null: false
    t.string "status", null: false
    t.datetime "created_at", null: false
    t.index ["post_id"], name: "index_editorial_changes_on_post_id"
    t.index ["user_id"], name: "index_editorial_changes_on_user_id"
  end

  create_table "estimate_uploads", force: :cascade do |t|
    t.integer "project_id", null: false
    t.string "file"
    t.string "status", default: "pending", null: false
    t.json "result"
    t.string "model"
    t.text "error"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_estimate_uploads_on_project_id"
  end

  create_table "follows", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "followable_type", null: false
    t.integer "followable_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["followable_type", "followable_id"], name: "index_follows_on_followable"
    t.index ["user_id", "followable_type", "followable_id"], name: "index_follows_uniqueness", unique: true
    t.index ["user_id"], name: "index_follows_on_user_id"
  end

  create_table "items", force: :cascade do |t|
    t.integer "scenario_id", null: false
    t.string "code", null: false
    t.integer "position", default: 0, null: false
    t.string "section", null: false
    t.boolean "pinned", default: false, null: false
    t.string "title", null: false
    t.string "description"
    t.string "size", null: false
    t.string "decision", null: false
    t.text "effect_text"
    t.string "effect_kind"
    t.text "reason"
    t.text "alternative"
    t.integer "evidence_count"
    t.string "evidence_note"
    t.string "second_opinion_by"
    t.text "second_opinion_text"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["scenario_id", "code"], name: "index_items_on_scenario_id_and_code", unique: true
    t.index ["scenario_id"], name: "index_items_on_scenario_id"
  end

  create_table "post_links", force: :cascade do |t|
    t.integer "post_id", null: false
    t.integer "linked_post_id", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["linked_post_id"], name: "index_post_links_on_linked_post_id"
    t.index ["post_id", "linked_post_id"], name: "index_post_links_on_post_id_and_linked_post_id", unique: true
    t.index ["post_id"], name: "index_post_links_on_post_id"
  end

  create_table "post_stages", force: :cascade do |t|
    t.integer "post_id", null: false
    t.string "stage", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id", "stage"], name: "index_post_stages_on_post_id_and_stage", unique: true
    t.index ["post_id"], name: "index_post_stages_on_post_id"
  end

  create_table "posts", force: :cascade do |t|
    t.integer "rubric_id"
    t.integer "category_id"
    t.string "title", null: false
    t.string "slug", null: false
    t.text "lead"
    t.string "cover"
    t.text "body"
    t.string "status", default: "draft", null: false
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "kind", default: "article", null: false
    t.integer "author_id"
    t.text "body_after"
    t.text "reject_reason"
    t.integer "reactions_count", default: 0, null: false
    t.integer "comments_count", default: 0, null: false
    t.text "search_text"
    t.boolean "card_ready", default: false, null: false
    t.index ["author_id"], name: "index_posts_on_author_id"
    t.index ["category_id"], name: "index_posts_on_category_id"
    t.index ["kind"], name: "index_posts_on_kind"
    t.index ["rubric_id"], name: "index_posts_on_rubric_id"
    t.index ["slug"], name: "index_posts_on_slug", unique: true
    t.index ["status", "published_at"], name: "index_posts_on_status_and_published_at"
  end

  create_table "price_reports", force: :cascade do |t|
    t.integer "user_id"
    t.integer "project_id"
    t.integer "category_id", null: false
    t.string "origin", default: "reader", null: false
    t.string "source_url"
    t.integer "budget_planned"
    t.integer "budget_actual", null: false
    t.integer "weeks_planned"
    t.integer "weeks_actual"
    t.text "added_scope"
    t.integer "year", null: false
    t.string "status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id", "status"], name: "index_price_reports_on_category_id_and_status"
    t.index ["category_id"], name: "index_price_reports_on_category_id"
    t.index ["project_id"], name: "index_price_reports_on_project_id"
    t.index ["user_id"], name: "index_price_reports_on_user_id"
  end

  create_table "project_results", force: :cascade do |t|
    t.integer "project_id", null: false
    t.integer "post_id"
    t.string "kind", null: false
    t.integer "scenario_version"
    t.integer "number"
    t.integer "total_amount"
    t.text "note"
    t.json "payload", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id"], name: "index_project_results_on_post_id"
    t.index ["project_id"], name: "index_project_results_on_project_id"
  end

  create_table "project_task_marks", force: :cascade do |t|
    t.integer "project_id", null: false
    t.integer "stage_task_id", null: false
    t.datetime "done_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id", "stage_task_id"], name: "index_project_task_marks_on_project_id_and_stage_task_id", unique: true
    t.index ["project_id"], name: "index_project_task_marks_on_project_id"
    t.index ["stage_task_id"], name: "index_project_task_marks_on_stage_task_id"
  end

  create_table "projects", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "category_id"
    t.string "title", null: false
    t.string "stage", default: "idea", null: false
    t.integer "budget_min"
    t.integer "budget_max"
    t.boolean "budget_unknown", default: false, null: false
    t.text "note"
    t.boolean "is_primary", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_projects_on_category_id"
    t.index ["user_id"], name: "index_projects_on_user_id"
    t.index ["user_id"], name: "index_projects_one_primary", unique: true, where: "is_primary"
  end

  create_table "question_details", force: :cascade do |t|
    t.integer "post_id", null: false
    t.integer "project_id"
    t.string "stage"
    t.integer "best_answer_id"
    t.integer "article_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "public_title"
    t.index ["article_id"], name: "index_question_details_on_article_id"
    t.index ["best_answer_id"], name: "index_question_details_on_best_answer_id"
    t.index ["post_id"], name: "index_question_details_on_post_id", unique: true
    t.index ["project_id"], name: "index_question_details_on_project_id"
  end

  create_table "reactions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "reactable_type", null: false
    t.integer "reactable_id", null: false
    t.string "kind", default: "useful", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reactable_type", "reactable_id"], name: "index_reactions_on_reactable"
    t.index ["user_id", "reactable_type", "reactable_id", "kind"], name: "index_reactions_uniqueness", unique: true
    t.index ["user_id"], name: "index_reactions_on_user_id"
  end

  create_table "rubrics", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.text "description"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_rubrics_on_slug", unique: true
  end

  create_table "rules", force: :cascade do |t|
    t.integer "scenario_id", null: false
    t.string "code", null: false
    t.integer "kept_item_id", null: false
    t.integer "removed_item_id", null: false
    t.text "message", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["kept_item_id"], name: "index_rules_on_kept_item_id"
    t.index ["removed_item_id"], name: "index_rules_on_removed_item_id"
    t.index ["scenario_id", "code"], name: "index_rules_on_scenario_id_and_code", unique: true
    t.index ["scenario_id"], name: "index_rules_on_scenario_id"
  end

  create_table "scenario_versions", force: :cascade do |t|
    t.integer "scenario_id", null: false
    t.integer "number", null: false
    t.json "snapshot", default: {}, null: false
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["scenario_id", "number"], name: "index_scenario_versions_on_scenario_id_and_number", unique: true
    t.index ["scenario_id"], name: "index_scenario_versions_on_scenario_id"
  end

  create_table "scenarios", force: :cascade do |t|
    t.integer "post_id", null: false
    t.string "customer_name", null: false
    t.json "customer_facts", default: [], null: false
    t.text "site_goal"
    t.text "method_text"
    t.string "reviewed_by"
    t.integer "sample_size"
    t.integer "published_version"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id"], name: "index_scenarios_on_post_id", unique: true
  end

  create_table "stage_tasks", force: :cascade do |t|
    t.string "stage", null: false
    t.integer "position", default: 0, null: false
    t.string "title", null: false
    t.text "hint"
    t.integer "post_id"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id"], name: "index_stage_tasks_on_post_id"
  end

  create_table "subscribers", force: :cascade do |t|
    t.string "email", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_subscribers_on_email", unique: true
  end

  create_table "taggings", force: :cascade do |t|
    t.integer "tag_id"
    t.string "taggable_type"
    t.integer "taggable_id"
    t.string "tagger_type"
    t.integer "tagger_id"
    t.string "context", limit: 128
    t.datetime "created_at", precision: nil
    t.string "tenant", limit: 128
    t.index ["context"], name: "index_taggings_on_context"
    t.index ["tag_id", "taggable_id", "taggable_type", "context", "tagger_id", "tagger_type"], name: "taggings_idx", unique: true
    t.index ["tag_id"], name: "index_taggings_on_tag_id"
    t.index ["taggable_id", "taggable_type", "context"], name: "taggings_taggable_context_idx"
    t.index ["taggable_id", "taggable_type", "tagger_id", "context"], name: "taggings_idy"
    t.index ["taggable_id"], name: "index_taggings_on_taggable_id"
    t.index ["taggable_type", "taggable_id"], name: "index_taggings_on_taggable_type_and_taggable_id"
    t.index ["taggable_type"], name: "index_taggings_on_taggable_type"
    t.index ["tagger_id", "tagger_type"], name: "index_taggings_on_tagger_id_and_tagger_type"
    t.index ["tagger_id"], name: "index_taggings_on_tagger_id"
    t.index ["tagger_type", "tagger_id"], name: "index_taggings_on_tagger_type_and_tagger_id"
    t.index ["tenant"], name: "index_taggings_on_tenant"
  end

  create_table "tags", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "taggings_count", default: 0
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.integer "failed_attempts", default: 0, null: false
    t.datetime "locked_at"
    t.string "role", default: "user", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "nickname"
    t.string "nickname_key"
    t.string "kind", default: "customer", null: false
    t.string "bio"
    t.datetime "feed_seen_at"
    t.datetime "remember_created_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["nickname_key"], name: "index_users_on_nickname_key", unique: true
  end

  create_table "viewings", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "post_id", null: false
    t.datetime "viewed_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id"], name: "index_viewings_on_post_id"
    t.index ["user_id", "post_id"], name: "index_viewings_on_user_id_and_post_id", unique: true
    t.index ["user_id"], name: "index_viewings_on_user_id"
  end

  add_foreign_key "analytics_events", "scenarios"
  add_foreign_key "answers", "posts"
  add_foreign_key "answers", "users", on_delete: :nullify
  add_foreign_key "calc_settings", "scenarios"
  add_foreign_key "case_block_marks", "case_details"
  add_foreign_key "case_block_marks", "checklist_blocks"
  add_foreign_key "case_details", "posts"
  add_foreign_key "checklist_blocks", "categories"
  add_foreign_key "collection_items", "collections"
  add_foreign_key "collections", "users"
  add_foreign_key "comments", "comments", column: "parent_id"
  add_foreign_key "comments", "posts"
  add_foreign_key "comments", "users", on_delete: :nullify
  add_foreign_key "editorial_changes", "posts", on_delete: :cascade
  add_foreign_key "editorial_changes", "users", on_delete: :nullify
  add_foreign_key "estimate_uploads", "projects"
  add_foreign_key "follows", "users"
  add_foreign_key "items", "scenarios"
  add_foreign_key "post_links", "posts"
  add_foreign_key "post_links", "posts", column: "linked_post_id"
  add_foreign_key "post_stages", "posts"
  add_foreign_key "posts", "categories"
  add_foreign_key "posts", "rubrics"
  add_foreign_key "posts", "users", column: "author_id", on_delete: :nullify
  add_foreign_key "price_reports", "categories"
  add_foreign_key "price_reports", "projects", on_delete: :nullify
  add_foreign_key "price_reports", "users", on_delete: :nullify
  add_foreign_key "project_results", "posts", on_delete: :nullify
  add_foreign_key "project_results", "projects"
  add_foreign_key "project_task_marks", "projects"
  add_foreign_key "project_task_marks", "stage_tasks"
  add_foreign_key "projects", "categories"
  add_foreign_key "projects", "users"
  add_foreign_key "question_details", "answers", column: "best_answer_id", on_delete: :nullify
  add_foreign_key "question_details", "posts"
  add_foreign_key "question_details", "posts", column: "article_id", on_delete: :nullify
  add_foreign_key "question_details", "projects", on_delete: :nullify
  add_foreign_key "reactions", "users"
  add_foreign_key "rules", "items", column: "kept_item_id"
  add_foreign_key "rules", "items", column: "removed_item_id"
  add_foreign_key "rules", "scenarios"
  add_foreign_key "scenario_versions", "scenarios"
  add_foreign_key "scenarios", "posts"
  add_foreign_key "stage_tasks", "posts", on_delete: :nullify
  add_foreign_key "taggings", "tags"
  add_foreign_key "viewings", "posts"
  add_foreign_key "viewings", "users"
end
