class AddEditorialReview < ActiveRecord::Migration[8.1]
  def change
    add_column :question_details, :public_title, :string
    create_table :editorial_changes do |t|
      t.references :post, null: false, foreign_key: { on_delete: :cascade }
      t.references :user, foreign_key: { on_delete: :nullify }
      t.string :event, null: false
      t.string :status, null: false
      t.datetime :created_at, null: false
    end
  end
end
