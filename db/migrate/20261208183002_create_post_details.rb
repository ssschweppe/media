# Всё, что дополняет пост: ссылки «Дальше», стадии, кейс редакции с отметками по чек-листу
class CreatePostDetails < ActiveRecord::Migration[8.1]
  def change
    create_table :post_links do |t|
      t.references :post, null: false, foreign_key: true
      t.references :linked_post, null: false, foreign_key: { to_table: :posts }
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index %i[post_id linked_post_id], unique: true
    end

    create_table :post_stages do |t|
      t.references :post, null: false, foreign_key: true
      t.string :stage, null: false
      t.timestamps
      t.index %i[post_id stage], unique: true
    end

    create_table :case_details do |t|
      t.references :post, null: false, foreign_key: true, index: { unique: true }
      t.string :source_url, null: false
      t.integer :budget_amount, null: false
      t.integer :budget_initial_amount
      t.integer :duration_weeks
      t.text :studio_changes
      t.text :outcome
      t.timestamps
    end

    create_table :checklist_blocks do |t|
      t.string :code, null: false
      t.integer :position, null: false, default: 0
      t.string :title, null: false
      t.text :hint
      t.text :why_it_matters
      t.text :question
      t.string :level, null: false, default: "required"
      t.boolean :active, null: false, default: true
      t.timestamps
      t.index :code, unique: true
    end

    create_table :case_block_marks do |t|
      t.references :case_detail, null: false, foreign_key: true
      t.references :checklist_block, null: false, foreign_key: true
      t.string :mark_initial, null: false, default: "unknown"
      t.string :mark_final, null: false, default: "unknown"
      t.timestamps
      t.index %i[case_detail_id checklist_block_id], unique: true
    end
  end
end
