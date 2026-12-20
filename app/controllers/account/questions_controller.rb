class Account::QuestionsController < Account::BaseController
  before_action :load_rejected, only: %i[edit update]

  def index
    @questions = questions.includes(question_detail: %i[project best_answer]).order(created_at: :desc)
  end

  def show
    @question = questions.find(params.expect(:id))
    @answer = @question.question_detail&.best_answer
    if !prefetch_request? && @question.published? && @answer&.status == "visible"
      viewing = current_user.viewings.find_or_initialize_by(post: @question)
      viewing.update!(viewed_at: @answer.updated_at) if viewing.viewed_at != @answer.updated_at
    end
  end

  def new
    @question = current_user.posts.questions.build
    @question.build_question_detail(project: current_user.primary_project)
    render :form
  end

  def create
    @question = current_user.posts.questions.build
    @question.build_question_detail
    update
  end

  def edit
    render :form
  end

  def update
    project = current_user.projects.find(params[:project_id]) if params[:project_id].present?
    @question.assign_attributes(params.require(:post).permit(:title, :body))
    @question.status = "pending"
    @question.reject_reason = nil
    @question.category = project&.category
    detail = @question.question_detail || @question.build_question_detail
    detail.assign_attributes(project: project, stage: project&.stage)
    @question.errors.add(:body, :blank) if @question.body.blank?
    if @question.errors.any? || !@question.valid?
      return render :form, status: :unprocessable_content
    end

    Post.transaction do
      @question.save!
      detail.save!
    end
    redirect_to account_questions_path, status: :see_other
  end

  private

  def load_rejected
    @question = questions.where(status: "rejected").find(params.expect(:id))
  end
end
