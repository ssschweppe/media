# Интерактив «Что бы мы выкинули»: сценарий, пункты ТЗ, правила, настройки расчёта, версии
class CreateFlagship < ActiveRecord::Migration[8.1]
  def change
    create_table :scenarios do |t|
      t.references :post, null: false, foreign_key: true, index: { unique: true }
      t.string :customer_name, null: false
      t.json :customer_facts, null: false, default: []
      t.text :site_goal
      t.text :method_text
      t.string :reviewed_by
      t.integer :sample_size
      t.integer :published_version
      t.timestamps
    end

    create_table :items do |t|
      t.references :scenario, null: false, foreign_key: true
      t.string :code, null: false
      t.integer :position, null: false, default: 0
      t.string :section, null: false
      t.boolean :pinned, null: false, default: false
      t.string :title, null: false
      t.string :description
      t.string :size, null: false
      t.string :decision, null: false
      t.text :effect_text
      t.string :effect_kind
      t.text :reason
      t.text :alternative
      t.integer :evidence_count
      t.string :evidence_note
      t.string :second_opinion_by
      t.text :second_opinion_text
      t.timestamps
      t.index %i[scenario_id code], unique: true
    end

    create_table :rules do |t|
      t.references :scenario, null: false, foreign_key: true
      t.string :code, null: false
      t.references :kept_item, null: false, foreign_key: { to_table: :items }
      t.references :removed_item, null: false, foreign_key: { to_table: :items }
      t.text :message, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index %i[scenario_id code], unique: true
    end

    create_table :calc_settings do |t|
      t.references :scenario, null: false, foreign_key: true, index: { unique: true }
      t.json :hours, null: false, default: {}
      t.integer :rate_min
      t.integer :rate_max
      t.integer :reserve_pct
      t.integer :hosting_min
      t.integer :hosting_max
      t.integer :team_hours_per_week
      t.decimal :budget_k, precision: 6, scale: 3
      t.integer :budget_step
      t.boolean :verified, null: false, default: false
      t.string :telegram_url
      t.string :feedback_email
      t.timestamps
    end

    create_table :scenario_versions do |t|
      t.references :scenario, null: false, foreign_key: true
      t.integer :number, null: false
      t.json :snapshot, null: false, default: {}
      t.datetime :published_at
      t.timestamps
      t.index %i[scenario_id number], unique: true
    end

    create_table :analytics_events do |t|
      t.references :scenario, null: false, foreign_key: true
      t.integer :version
      t.string :name, null: false
      t.string :session_key
      t.json :params
      t.datetime :occurred_at, null: false
      t.timestamps
    end
  end
end
