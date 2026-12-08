class Api::V1::QuestionsController < Api::V1::BaseController
  def index
    @questions = Post.published.questions.latest.includes(:category, :tags, :question_detail, :answers)
  end

  def show
    @question = Post.published.questions.find_by!(slug: params.expect(:slug))
    # Лучший ответ первым, остальные по времени
    @answers = @question.answers.visible.order(:created_at).includes(:user).sort_by { |a| a.best? ? 0 : 1 }
  end
end
