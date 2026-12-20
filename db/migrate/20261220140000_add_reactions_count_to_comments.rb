class AddReactionsCountToComments < ActiveRecord::Migration[8.1]
  def change
    add_column :comments, :reactions_count, :integer, null: false, default: 0
  end
end
