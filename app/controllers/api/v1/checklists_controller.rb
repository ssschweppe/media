class Api::V1::ChecklistsController < Api::V1::BaseController
  def show
    @category = Category.find_by!(slug: params.expect(:slug))
    @blocks = ChecklistBlock.for_category(@category)
  end
end
