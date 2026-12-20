# Общее для API: без сессий, CSRF и шаблонов страниц
class Api::V1::BaseController < ActionController::API
  # markdown для текста материала
  helper ApplicationHelper, UiHelper

  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: "not_found" }, status: :not_found
  end
end
