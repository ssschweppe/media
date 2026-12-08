# Ядро v4 «Мой проект»: профиль задачи, результаты, вопросы, база цен, чек-лист по стадиям
class CreateMyProject < ActiveRecord::Migration[8.1]
  def change
    create_table :projects do |t|
      t.references :user, null: false, foreign_key: true
      t.references :category, foreign_key: true
      t.string :title, null: false
      t.string :stage, null: false, default: "idea"
      t.integer :budget_min
      t.integer :budget_max
      t.boolean :budget_unknown, null: false, default: false
      t.text :note
      t.boolean :is_primary, null: false, default: false
      t.timestamps
      # Основной проект у пользователя только один
      t.index :user_id, unique: true, where: "is_primary", name: "index_projects_one_primary"
    end

    create_table :project_results do |t|
      t.references :project, null: false, foreign_key: true
      t.references :post, foreign_key: { on_delete: :nullify }
      t.string :kind, null: false
      t.integer :scenario_version
      t.integer :number
      t.integer :total_amount
      t.text :note
      t.json :payload, null: false, default: {}
      t.timestamps
    end

    create_table :question_details do |t|
      t.references :post, null: false, foreign_key: true, index: { unique: true }
      t.references :project, foreign_key: { on_delete: :nullify }
      t.string :stage
      t.references :best_answer, foreign_key: { to_table: :answers, on_delete: :nullify }
      t.references :article, foreign_key: { to_table: :posts, on_delete: :nullify }
      t.timestamps
    end

    # user пуст у гостя: цену можно прислать без регистрации
    create_table :price_reports do |t|
      t.references :user, foreign_key: { on_delete: :nullify }
      t.references :project, foreign_key: { on_delete: :nullify }
      t.references :category, null: false, foreign_key: true
      t.string :origin, null: false, default: "reader"
      t.string :source_url
      t.integer :budget_planned
      t.integer :budget_actual, null: false
      t.integer :weeks_planned
      t.integer :weeks_actual
      t.text :added_scope
      t.integer :year, null: false
      t.string :status, null: false, default: "pending"
      t.timestamps
      t.index %i[category_id status]
    end

    create_table :stage_tasks do |t|
      t.string :stage, null: false
      t.integer :position, null: false, default: 0
      t.string :title, null: false
      t.text :hint
      t.references :post, foreign_key: { on_delete: :nullify }
      t.boolean :active, null: false, default: true
      t.timestamps
    end

    create_table :project_task_marks do |t|
      t.references :project, null: false, foreign_key: true
      t.references :stage_task, null: false, foreign_key: true
      t.datetime :done_at, null: false
      t.timestamps
      t.index %i[project_id stage_task_id], unique: true
    end

    create_table :viewings do |t|
      t.references :user, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true
      t.datetime :viewed_at, null: false
      t.timestamps
      t.index %i[user_id post_id], unique: true
    end

    create_table :estimate_uploads do |t|
      t.references :project, null: false, foreign_key: true
      t.string :file
      t.string :status, null: false, default: "pending"
      t.json :result
      t.string :model
      t.text :error
      t.timestamps
    end
  end
end
