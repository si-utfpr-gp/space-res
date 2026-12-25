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

ActiveRecord::Schema[8.1].define(version: 2026_12_24_210800) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "btree_gist"
  enable_extension "pg_catalog.plpgsql"

  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "audit_logs", force: :cascade do |t|
    t.bigint "user_id"
    t.string "action", null: false
    t.string "auditable_type", null: false
    t.bigint "auditable_id", null: false
    t.string "auditable_label", null: false
    t.text "intervention_justification"
    t.datetime "created_at", null: false
    t.index ["auditable_type", "auditable_id"], name: "index_audit_logs_on_auditable"
    t.index ["created_at"], name: "index_audit_logs_on_created_at"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
  end

  create_table "buildings", force: :cascade do |t|
    t.bigint "campus_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "status", default: "active", null: false
    t.index ["campus_id", "name"], name: "index_buildings_on_campus_id_and_name", unique: true
    t.check_constraint "status::text = ANY (ARRAY['active'::character varying, 'inactive'::character varying]::text[])", name: "buildings_status_known"
  end

  create_table "campi", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_campi_on_name", unique: true
  end

  create_table "departments", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "campus_id", null: false
    t.index ["campus_id", "name"], name: "index_departments_on_campus_id_and_name", unique: true
  end

  create_table "institutional_schedule_slots", force: :cascade do |t|
    t.integer "weekday", null: false
    t.string "period", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["weekday", "period"], name: "index_institutional_schedule_slots_on_weekday_and_period", unique: true
    t.check_constraint "period::text ~ '^([MT][1-6]|N[1-5])$'::text", name: "institutional_schedule_slots_period_known"
    t.check_constraint "weekday >= 0 AND weekday <= 6", name: "institutional_schedule_slots_weekday_known"
  end

  create_table "reservation_requests", force: :cascade do |t|
    t.bigint "space_id", null: false
    t.bigint "requester_id", null: false
    t.bigint "usage_term_version_id", null: false
    t.date "date", null: false
    t.string "first_period", null: false
    t.string "last_period", null: false
    t.text "justification", null: false
    t.string "status", default: "under_review", null: false
    t.bigint "decided_by_id"
    t.datetime "decided_at"
    t.text "denial_reason"
    t.text "intervention_justification"
    t.boolean "supervision_confirmed", default: false, null: false
    t.boolean "accompaniment_confirmed", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["decided_by_id"], name: "index_reservation_requests_on_decided_by_id"
    t.index ["requester_id"], name: "index_reservation_requests_on_requester_id"
    t.index ["space_id", "date"], name: "index_reservation_requests_on_space_id_and_date"
    t.index ["usage_term_version_id"], name: "index_reservation_requests_on_usage_term_version_id"
    t.check_constraint "\"left\"(first_period::text, 1) = \"left\"(last_period::text, 1) AND first_period::text <= last_period::text", name: "reservation_requests_periods_in_order_in_one_shift"
    t.check_constraint "first_period::text ~ '^([MT][1-6]|N[1-5])$'::text AND last_period::text ~ '^([MT][1-6]|N[1-5])$'::text", name: "reservation_requests_periods_known"
    t.check_constraint "status::text <> 'denied'::text OR denial_reason IS NOT NULL", name: "reservation_requests_denial_has_reason"
    t.check_constraint "status::text = ANY (ARRAY['under_review'::character varying, 'approved'::character varying, 'denied'::character varying, 'cancelled'::character varying, 'completed'::character varying]::text[])", name: "reservation_requests_status_known"
    t.exclusion_constraint "space_id WITH =, date WITH =, int4range(strpos('M1M2M3M4M5M6T1T2T3T4T5T6N1N2N3N4N5'::text, (first_period)::text), strpos('M1M2M3M4M5M6T1T2T3T4T5T6N1N2N3N4N5'::text, (last_period)::text), '[]'::text) WITH &&", where: "(status)::text = 'approved'::text", using: :gist, name: "reservation_requests_no_double_booking"
  end

  create_table "scheduled_occupation_occurrences", force: :cascade do |t|
    t.bigint "scheduled_occupation_id", null: false
    t.date "date", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["scheduled_occupation_id", "date"], name: "idx_on_scheduled_occupation_id_date_07f19baf35", unique: true
  end

  create_table "scheduled_occupations", force: :cascade do |t|
    t.bigint "space_id", null: false
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.integer "weekday", null: false
    t.string "first_period", null: false
    t.string "last_period", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["space_id"], name: "index_scheduled_occupations_on_space_id"
    t.check_constraint "\"left\"(first_period::text, 1) = \"left\"(last_period::text, 1) AND first_period::text <= last_period::text", name: "scheduled_occupations_periods_in_order_in_one_shift"
    t.check_constraint "first_period::text ~ '^([MT][1-6]|N[1-5])$'::text AND last_period::text ~ '^([MT][1-6]|N[1-5])$'::text", name: "scheduled_occupations_periods_known"
    t.check_constraint "starts_on <= ends_on", name: "scheduled_occupations_dates_in_order"
    t.check_constraint "weekday >= 0 AND weekday <= 6", name: "scheduled_occupations_weekday_known"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "token"
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "space_responsibilities", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "space_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["space_id"], name: "index_space_responsibilities_on_space_id"
    t.index ["user_id", "space_id"], name: "index_space_responsibilities_on_user_id_and_space_id", unique: true
  end

  create_table "spaces", force: :cascade do |t|
    t.bigint "campus_id", null: false
    t.bigint "building_id"
    t.bigint "department_id"
    t.bigint "usage_term_id"
    t.string "name", null: false
    t.text "description", null: false
    t.boolean "requires_approval", default: false, null: false
    t.string "status", default: "available", null: false
    t.string "unavailability_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "parent_id"
    t.string "category"
    t.integer "min_advance_hours", default: 0, null: false
    t.boolean "requires_supervision", default: false, null: false
    t.boolean "requires_accompaniment", default: false, null: false
    t.boolean "requires_technical_preparation", default: false, null: false
    t.index "building_id, lower((name)::text)", name: "index_spaces_on_building_id_and_lower_name", unique: true
    t.index "campus_id, lower((name)::text)", name: "index_spaces_on_campus_id_and_lower_name_without_building", unique: true, where: "((building_id IS NULL) AND (parent_id IS NULL))"
    t.index "parent_id, lower((name)::text)", name: "index_spaces_on_parent_id_and_lower_name", unique: true
    t.index ["campus_id"], name: "index_spaces_on_campus_id"
    t.index ["department_id"], name: "index_spaces_on_department_id"
    t.index ["usage_term_id"], name: "index_spaces_on_usage_term_id"
    t.check_constraint "(status::text = 'unavailable'::text) = (unavailability_reason IS NOT NULL)", name: "spaces_unavailability_reason_matches_status"
    t.check_constraint "category::text = ANY (ARRAY['classroom'::character varying, 'laboratory'::character varying, 'auditorium'::character varying, 'meeting_room'::character varying, 'sports_court'::character varying]::text[])", name: "spaces_category_known"
    t.check_constraint "min_advance_hours >= 0", name: "spaces_min_advance_hours_not_negative"
    t.check_constraint "parent_id <> id", name: "spaces_parent_is_another_space"
    t.check_constraint "parent_id IS NULL OR building_id IS NULL AND usage_term_id IS NULL AND category IS NULL", name: "spaces_subspace_uses_data_of_parent"
    t.check_constraint "status::text = ANY (ARRAY['available'::character varying, 'unavailable'::character varying, 'deactivated'::character varying]::text[])", name: "spaces_status_known"
  end

  create_table "usage_term_versions", force: :cascade do |t|
    t.bigint "usage_term_id", null: false
    t.string "title", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.index ["usage_term_id"], name: "index_usage_term_versions_on_usage_term_id"
  end

  create_table "usage_terms", force: :cascade do |t|
    t.string "title", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((title)::text)", name: "index_usage_terms_on_lower_title", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "department_id"
    t.string "role", default: "user", null: false
    t.string "institutional_link"
    t.index ["department_id"], name: "index_users_on_department_id"
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.check_constraint "institutional_link::text = ANY (ARRAY['student'::character varying, 'faculty'::character varying, 'staff'::character varying]::text[])", name: "users_institutional_link_known"
    t.check_constraint "role::text = ANY (ARRAY['user'::character varying, 'responsible'::character varying, 'admin'::character varying]::text[])", name: "users_role_known"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "audit_logs", "users"
  add_foreign_key "buildings", "campi"
  add_foreign_key "departments", "campi"
  add_foreign_key "reservation_requests", "spaces"
  add_foreign_key "reservation_requests", "usage_term_versions"
  add_foreign_key "reservation_requests", "users", column: "decided_by_id"
  add_foreign_key "reservation_requests", "users", column: "requester_id"
  add_foreign_key "scheduled_occupation_occurrences", "scheduled_occupations", on_delete: :cascade
  add_foreign_key "scheduled_occupations", "spaces"
  add_foreign_key "sessions", "users"
  add_foreign_key "space_responsibilities", "spaces"
  add_foreign_key "space_responsibilities", "users"
  add_foreign_key "spaces", "buildings"
  add_foreign_key "spaces", "campi"
  add_foreign_key "spaces", "departments"
  add_foreign_key "spaces", "spaces", column: "parent_id"
  add_foreign_key "spaces", "usage_terms"
  add_foreign_key "usage_term_versions", "usage_terms"
  add_foreign_key "users", "departments"
end
