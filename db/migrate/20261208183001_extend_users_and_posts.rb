class ExtendUsersAndPosts < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :nickname, :string
    add_column :users, :nickname_key, :string
    add_column :users, :kind, :string, null: false, default: "customer"
    add_column :users, :bio, :string
    add_column :users, :feed_seen_at, :datetime
    # Тем, кто зарегистрировался раньше, ставим временный ник
    execute "UPDATE users SET nickname = 'user' || id, nickname_key = 'user' || id"
    add_index :users, :nickname_key, unique: true

    add_column :posts, :kind, :string, null: false, default: "article"
    add_reference :posts, :author, foreign_key: { to_table: :users, on_delete: :nullify }
    add_column :posts, :body_after, :text
    add_column :posts, :reject_reason, :text
    add_column :posts, :reactions_count, :integer, null: false, default: 0
    add_column :posts, :comments_count, :integer, null: false, default: 0
    add_column :posts, :search_text, :text
    add_index :posts, :kind
    # У вопроса читателя нет редакционной рубрики
    change_column_null :posts, :rubric_id, true
  end

  def down
    change_column_null :posts, :rubric_id, false
    remove_index :posts, :kind
    remove_columns :posts, :kind, :body_after, :reject_reason, :reactions_count, :comments_count, :search_text
    remove_reference :posts, :author, foreign_key: { to_table: :users }
    remove_index :users, :nickname_key
    remove_columns :users, :nickname, :nickname_key, :kind, :bio, :feed_seen_at
  end
end
