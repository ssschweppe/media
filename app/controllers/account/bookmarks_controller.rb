class Account::BookmarksController < Account::BaseController
  def index
    @counts = saved_posts.group(:rubric_id).count
    @rubrics = Rubric.ordered.where(id: @counts.keys)
    @rubric = @rubrics.find_by!(slug: params[:rubric]) if params[:rubric].present?
    @posts = saved_posts.includes(:rubric).order(published_at: params[:sort] == "old" ? :asc : :desc)
    @posts = @posts.where(rubric: @rubric) if @rubric
  end
end
