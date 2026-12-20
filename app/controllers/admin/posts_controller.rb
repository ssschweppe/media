class Admin::PostsController < Admin::BaseController
  before_action :set_post, only: %i[ show edit update destroy ]

  def index
    filters = params.permit(:status, :kind, :rubric_id, :q, :page).to_h.compact_blank
    session[:post_filters] = filters.transform_values { |value| value.first(120) } unless prefetch_request?
    scope = Post.includes(:rubric, :category).order(created_at: :desc, id: :desc)
    scope = scope.where(status: filters[:status]) if Post::STATUSES.key?(filters[:status])
    scope = scope.where(kind: filters[:kind]) if Post::KINDS.key?(filters[:kind])
    scope = scope.where(rubric_id: filters[:rubric_id]) if filters[:rubric_id]
    if filters[:q]
      slug = "%#{Post.sanitize_sql_like(filters[:q].strip.downcase)}%"
      scope = scope.search(filters[:q]).or(scope.where("posts.slug LIKE ?", slug))
    end
    @posts = paginate(scope)
  end

  def show
  end

  def new
    @post = Post.new(card_ready: true)
  end

  def edit
  end

  def create
    return preview if params[:preview] == "1"

    @post = Post.new(post_params)
    @post.author = current_user

    if save_post("Пост создан")
      redirect_to admin_post_path(@post), notice: "Пост создан"
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    return preview if params[:preview] == "1"

    if save_post("Пост изменён") { @post.assign_attributes(post_params) }
      redirect_to admin_post_path(@post), notice: "Пост сохранён"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @post.destroy!
    redirect_to admin_posts_path(session[:post_filters] || {}), notice: "Пост удалён", status: :see_other
  end

  private

  def save_post(event)
    Post.transaction do
      yield if block_given?
      raise ActiveRecord::Rollback unless @post.save

      record_change(@post, event)
    end
  end

  def preview
    # Отдельный объект не изменяет связи сохранённого поста при просмотре правок.
    author = @post&.author || current_user
    @post = Post.new(post_params.except(:stages).merge(author: author))
    unless @post.rubric && @post.title.present? && @post.body.present?
      return render plain: "Для предпросмотра заполните заголовок, рубрику и текст.", status: :unprocessable_content
    end

    @preview = true
    @linked = []
    render "posts/show", layout: "application"
  end

  def set_post
    @post = Post.find(params.expect(:id))
    redirect_to admin_question_path(@post), status: :see_other if @post.question? && action_name != "destroy"
  end

  def post_params
    fields = params.expect(post: [ :rubric_id, :category_id, :title, :slug, :lead,
                                   :card_ready, :body, :status, :kind, :tag_list, { stages: [] } ])
    raise ActionController::BadRequest if fields[:kind] == "question"
    fields[:slug] = @post.slug if @post && helpers.example_for(@post)
    fields
  end
end
