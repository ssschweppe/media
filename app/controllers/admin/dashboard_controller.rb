class Admin::DashboardController < Admin::BaseController
  def index
    @waiting_count = question_queue("waiting").count
    @rubrics_count = Rubric.count
    @categories_count = Category.count
    @posts_by_status = Post.group(:status).count
    @subscribers_count = Subscriber.count
  end
end
