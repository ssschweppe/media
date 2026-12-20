class MatchProfilesController < ApplicationController
  def update
    category = Category.find(params.expect(:category_id))
    stage = params.expect(:stage)
    return head :unprocessable_content unless ProjectStages::STAGES.key?(stage)

    if (project = current_user&.primary_project)
      session[:feed_match] = { "project_id" => project.id, "category_id" => category.id, "stage" => stage }
    else
      cookies.delete(match_cookie(:tk_match_disabled))
      cookies.signed[match_cookie(:tk_match_category)] = { value: category.id, expires: 180.days.from_now, httponly: true }
      cookies.signed[match_cookie(:tk_match_stage)] = { value: stage, expires: 180.days.from_now, httponly: true }
    end
    filters = params.permit(filters: [ :q, :type, :stage, :tag ]).to_h.fetch(:filters, {}).merge(mine: 1)
    destination = UiHelper::SECTIONS.key?(params[:rubric]) ? rubric_path(params[:rubric], filters) : materials_path(filters)
    redirect_to destination, status: :see_other
  end
end
