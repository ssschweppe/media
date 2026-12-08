# Обсуждение и взаимодействие: комментарии, ответы на вопросы, «Полезно», подборки, подписки
class CreateInteractions < ActiveRecord::Migration[8.1]
  def change
    # parent_id — self join: ответ на комментарий лежит в той же таблице
    create_table :comments do |t|
      t.references :post, null: false, foreign_key: true
      t.references :user, foreign_key: { on_delete: :nullify }
      t.references :parent, foreign_key: { to_table: :comments }
      t.text :body, null: false
      t.string :status, null: false, default: "visible"
      t.timestamps
    end

    create_table :answers do |t|
      t.references :post, null: false, foreign_key: true
      t.references :user, foreign_key: { on_delete: :nullify }
      t.text :body, null: false
      t.string :status, null: false, default: "visible"
      t.integer :reactions_count, null: false, default: 0
      t.timestamps
    end

    # Полиморфные связи: «Полезно» и подборки работают и с постами, и с ответами
    create_table :reactions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :reactable, polymorphic: true, null: false
      t.string :kind, null: false, default: "useful"
      t.timestamps
      t.index %i[user_id reactable_type reactable_id kind], unique: true, name: "index_reactions_uniqueness"
    end

    create_table :collections do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.boolean :is_public, null: false, default: false
      t.timestamps
    end

    create_table :collection_items do |t|
      t.references :collection, null: false, foreign_key: true
      t.references :item, polymorphic: true, null: false
      t.string :note
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index %i[collection_id item_type item_id], unique: true, name: "index_collection_items_uniqueness"
    end

    create_table :follows do |t|
      t.references :user, null: false, foreign_key: true
      t.references :followable, polymorphic: true, null: false
      t.timestamps
      t.index %i[user_id followable_type followable_id], unique: true, name: "index_follows_uniqueness"
    end
  end
end
