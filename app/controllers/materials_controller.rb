class MaterialsController < ApplicationController
  def index
    @slug = params[:rubric]
    raise ActiveRecord::RecordNotFound if @slug && !UiHelper::SECTIONS.key?(@slug)

    if @slug
      @variant = UiHelper::SECTIONS.fetch(@slug).last.downcase
      @section = Rails.application.config_for(:rubrics, env: @variant)
    end

    @filters = params.permit(:stage, :type, :tag, :q, :mine).to_h.compact_blank
    project = current_user&.primary_project
    @project = project
    @match = project&.attributes&.slice("category_id", "stage") || guest_match
    if project
      @filters[:mine] ||= "1"
      override = session[:feed_match]
      @match = override if override && override["project_id"] == project.id
    end
    if @match && !project
      key = match_cookie(:tk_match_disabled)
      if params[:remember_mine] == "1" && request.format.html? && !prefetch_request?
        cookies.signed[key] = { value: @filters[:mine] == "0", expires: 180.days.from_now, httponly: true }
      end
      @filters[:mine] ||= cookies.signed[key] ? "0" : "1"
    end
    @filters.delete(:mine) unless @match && %w[0 1].include?(@filters[:mine])
    @invitation = !current_user && Array(cookies.signed[:read_posts]).size >= 2
    filter = MaterialsFilter.new(@filters, project: project, match: @match, user: current_user)
    @new_answer = current_user&.new_answer if @filters[:mine] == "1"
    @counts = filter.counts
    @total = @slug ? @counts.fetch(@slug, 0) : @counts.values.sum
    return render json: { label: helpers.materials_count(@total) } if request.format.json?

    posts = filter.posts(@slug, @variant)
    @batch_size = { nil => 12, "lens" => 5, "layers" => 5 }.fetch(@variant, 6)
    @limit = params[:limit].to_i.clamp(@batch_size, [ @total, @batch_size ].max)
    @posts = posts.limit(@limit)
    example = { "lens" => "museum-contract", "strike" => "construction" }[@variant]
    @highlight = posts.find_by(slug: example) if example
  end

  def ui
    @section = Rails.application.config_for(:rubrics, env: "quiz")
    @posts = Post.published.materials.includes(:rubric).latest.limit(3)
    @counts = Post.published.materials.joins(:rubric).group("rubrics.slug").count
  end

  def comparison
    return redirect_to(checklists_path) unless Rails.configuration.x.tools_ready
    return if params[:type].blank?

    @category = Category.find_by!(slug: params.expect(:type))
    @price = Integer(params[:price].to_s, 10, exception: false)
    unless @price&.between?(1, 999_999_999)
      flash.now[:alert] = "Введите целую сумму от 1 до 999 999 999 ₽."
      return render :comparison, status: :unprocessable_content
    end

    @summary = PriceReport.summary_for(@category)
  end

  def show
    @post = Post.published.materials.find_by!(slug: params.expect(:slug))
    if @post.rubric.slug != params[:rubric]
      return redirect_to material_path(@post.rubric.slug, @post.slug), status: :moved_permanently
    end
    unless prefetch_request?
      if current_user
        current_user.viewings.find_or_create_by!(post: @post)
      else
        cookies.signed[:read_posts] = { value: (Array(cookies.signed[:read_posts]) | [ @post.id ]).last(3),
                                        httponly: true, expires: 180.days.from_now }
      end
    end
    stage = current_user&.primary_project&.stage || cookies.signed[match_cookie(:tk_match_stage)]
    if ProjectStages::STAGES.key?(stage)
      @stage_posts = Post.published.materials.openable.where.not(id: @post.id)
        .where(id: PostStage.where(stage: stage).select(:post_id)).includes(:rubric).latest.limit(3)
    end
    @bookmark = current_user&.collections&.find_by(title: "Сохранённое")&.collection_items&.find_by(item: @post)
    @linked = @post.linked_posts.published.materials.openable.includes(:rubric).limit(3).to_a
    if @linked.empty?
      @linked = @post.rubric.posts.published.materials.openable.where.not(id: @post.id).latest.limit(3)
    end
    @comments = @post.comments.top_level.includes(:user, replies: :user)
    @comments = @comments.order(reactions_count: :desc) unless params[:sort] == "new"
    @comments = @comments.order(created_at: :desc, id: :desc)
    @liked_comments = current_user&.reactions&.where(reactable_type: "Comment", reactable_id: @post.comments.select(:id))&.pluck(:reactable_id) || []
    @liked = current_user&.reactions&.exists?(reactable: @post)
    render "posts/show"
  end
end
