# «Что проверить в смете»: выбор типа продукта и его чек-лист. Только чтение
class ChecklistsController < ApplicationController
  def index
    @categories = Category.ordered
  end

  # Пока раздел «Инструменты» заглушка, отдельные чек-листы ведут на неё.
  def show
    return redirect_to(checklists_path) unless Rails.configuration.x.tools_ready

    @category = Category.find_by!(slug: params.expect(:slug))
    @blocks = ChecklistBlock.for_category(@category)
  end
end
