class Api::V1::AboutController < Api::V1::BaseController
  def show
    @rubrics = Rubric.ordered
  end
end
