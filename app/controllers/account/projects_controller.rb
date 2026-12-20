class Account::ProjectsController < Account::BaseController
  before_action :load_project, only: %i[edit update primary destroy]

  def index
    @projects = current_user.projects.includes(:category, :project_results).order(is_primary: :desc, updated_at: :desc)
    @primary = @projects.first
    @posts = @primary.recommended_posts if @primary
  end

  def new
    @project = current_user.projects.build(category_id: guest_match&.dig("category_id"), stage: guest_match&.dig("stage") || "idea")
    show_form
  end

  def edit
    show_form
  end

  def preview
    @posts = preview_posts(params[:category_id], params[:stage])
    render partial: "preview"
  end

  def create
    @project = current_user.projects.build
    update
  end

  def update
    fields = params.require(:project).permit(:title, :category_id, :stage, :budget_min, :budget_max, :budget_unknown, :note, :is_primary)
    fields.delete(:is_primary) if @project.is_primary?
    @project.assign_attributes(fields)
    @project.budget_min = @project.budget_max = nil if @project.budget_unknown?
    if @project.save(context: :account)
      session.delete(:feed_match)
      redirect_to account_path, status: :see_other
    else
      show_form(:unprocessable_content)
    end
  end

  def primary
    session.delete(:feed_match)
    @project.update!(is_primary: true)
    redirect_to params[:home] == "1" ? root_path(anchor: "project") : account_path, status: :see_other
  end

  def destroy
    session.delete(:feed_match) if @project.is_primary?
    current_user.with_lock do
      @project.destroy!
      if @project.is_primary?
        current_user.projects.order(updated_at: :desc, id: :desc).first&.update!(is_primary: true)
      end
    end
    redirect_to account_path, status: :see_other
  end

  private

  def load_project
    @project = current_user.projects.find(params.expect(:id))
  end

  def show_form(status = :ok)
    @posts = preview_posts(@project.category_id, @project.stage)
    render :form, status: status
  end

  def preview_posts(category_id, stage)
    Post.recommended_for(category_id: category_id, stage: stage).openable.includes(:rubric)
  end
end
