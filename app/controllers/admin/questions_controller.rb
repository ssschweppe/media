class Admin::QuestionsController < Admin::BaseController
  before_action :load_question, only: %i[show update]

  def index
    @filter = params[:filter].presence_in(%w[waiting answered rejected]) || "waiting"
    @questions = paginate(question_queue(@filter).includes(:category, :question_detail).order(updated_at: :desc, id: :desc))
  end

  def show
  end

  def update
    decision = params[:decision]
    if decision == "publish"
      @public_title = params[:public_title].to_s.strip
      @body = params[:answer].to_s.strip
    elsif decision == "reject"
      @reason = params[:reason].to_s.strip
    end

    event = nil
    @question.with_lock do
      @detail = @question.question_detail || @question.build_question_detail
      @answer = @detail.best_answer
      case decision
      when "publish"
        @question.errors.add(:base, "Введите вопрос для публикации и ответ редакции.") if @public_title.blank? || @body.blank?
        @question.errors.add(:base, "Сократите ответ до 3 000 символов.") if @body.length > 3000
        unless @question.errors.any?
          @answer ||= @question.answers.build
          @answer.update!(user: current_user, body: @body, status: "visible")
          @detail.update!(best_answer: @answer, public_title: @public_title)
          @question.update!(status: "published", reject_reason: nil)
          event = "Ответ опубликован"
        end
      when "reject", "withdraw"
        if decision == "reject" && @reason.blank?
          @question.errors.add(:base, "Объясните автору, что нужно уточнить.")
        elsif decision == "withdraw" && !@question.published?
          @question.errors.add(:base, "Этот вопрос уже снят с публикации.")
        else
          @answer&.update!(status: "hidden")
          @question.update!(status: decision == "reject" ? "rejected" : "pending",
                            reject_reason: decision == "reject" ? @reason : nil)
          event = decision == "reject" ? "Вопрос возвращён автору" : "Ответ снят с публикации"
        end
      else
        raise ActionController::BadRequest
      end
      record_change(@question, event) if event
    end

    if @question.errors.any?
      render :show, status: :unprocessable_content
    else
      redirect_to admin_question_path(@question, params.permit(:filter, :page)), notice: event, status: :see_other
    end
  end

  private

  def load_question
    @question = Post.questions.find(params.expect(:id))
    @detail = @question.question_detail
    @answer = @detail&.best_answer
    @body = @answer&.body
    @public_title = @detail&.public_title.presence || (@question.title if @question.published?)
    @reason = @question.reject_reason
  end
end
