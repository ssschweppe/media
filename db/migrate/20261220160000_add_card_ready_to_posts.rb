class AddCardReadyToPosts < ActiveRecord::Migration[8.1]
  def change
    add_column :posts, :card_ready, :boolean, null: false, default: false
  end
end
