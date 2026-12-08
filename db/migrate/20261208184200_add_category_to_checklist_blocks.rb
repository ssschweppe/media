# Чек-лист зависит от типа продукта: блок без категории показывается всем
class AddCategoryToChecklistBlocks < ActiveRecord::Migration[8.1]
  def change
    add_reference :checklist_blocks, :category, foreign_key: true
  end
end
