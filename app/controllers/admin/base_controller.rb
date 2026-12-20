class Admin::BaseController < ApplicationController
  layout "admin"

  before_action :authenticate_user!
  before_action :require_admin!

  private

  def require_admin!
    raise CanCan::AccessDenied unless current_user.admin?
  end

  def paginate(scope)
    @pages = [ (scope.count / 20.0).ceil, 1 ].max
    @page = params[:page].to_i.clamp(1, @pages)
    scope.limit(20).offset((@page - 1) * 20)
  end

  def question_queue(filter)
    questions = Post.questions
    answered = questions.published.joins(question_detail: :best_answer).where(answers: { status: "visible" })
    case filter
    when "answered" then answered
    when "rejected" then questions.where(status: "rejected")
    else questions.where(status: %w[pending published]).where.not(id: answered.select(:id))
    end
  end

  def record_change(post, event)
    EditorialChange.create!(post: post, user: current_user, event: event, status: post.status)
  end
end
