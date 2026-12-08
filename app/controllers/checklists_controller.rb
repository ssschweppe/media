# «Что проверить в смете»: выбор типа продукта и его чек-лист. Только чтение
class ChecklistsController < ApplicationController
  def index
    @categories = Category.ordered
  end

  def show
    @category = Category.find_by!(slug: params.expect(:slug))
    @blocks = ChecklistBlock.for_category(@category)
  end
end
