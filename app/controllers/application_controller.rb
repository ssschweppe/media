class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern


  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  rescue_from CanCan::AccessDenied do |exception|
    respond_to do |format|
      format.json { head :forbidden }
      format.html do
        redirect_to (user_signed_in? ? root_path : new_user_session_path), alert: "Недостаточно прав"
      end
    end
  end
  # Devise по умолчанию пропускает только email и пароль, ник добавляем сами
  before_action :permit_nickname, if: :devise_controller?

  before_action :remember_source, if: :devise_controller?
  helper_method :guest_match, :match_cookie

  def match_cookie(name)
    current_user ? "#{name}_#{current_user.id}" : name
  end

  def guest_match(anonymous: false)
    legacy = cookies.signed[:tk_match] if anonymous || !current_user
    category_id = cookies.signed[anonymous ? :tk_match_category : match_cookie(:tk_match_category)] || legacy&.dig("category_id")
    stage = cookies.signed[anonymous ? :tk_match_stage : match_cookie(:tk_match_stage)] || legacy&.dig("stage")
    return unless ProjectStages::STAGES.key?(stage) && Category.exists?(id: category_id)

    { "category_id" => category_id, "stage" => stage }
  end

  def after_sign_in_path_for(resource)
    if !resource.projects.exists? && (match = guest_match(anonymous: true))
      cookies.signed[match_cookie(:tk_match_disabled)] = { value: cookies.signed[:tk_match_disabled] || false, expires: 180.days.from_now, httponly: true }
      match.each do |key, value|
        name = key == "category_id" ? :tk_match_category : :tk_match_stage
        cookies.signed[match_cookie(name)] = { value: value, expires: 180.days.from_now, httponly: true }
      end
    end
    %i[tk_match tk_match_category tk_match_stage tk_match_disabled].each { |name| cookies.delete(name) }
    destination = stored_location_for(resource)
    if (post_id = session.delete(:pending_bookmark)) && (post = Post.published.materials.find_by(id: post_id))
      list = resource.collections.find_or_create_by!(title: "Сохранённое")
      list.collection_items.find_or_create_by!(item: post)
      return material_path(post.rubric.slug, post.slug)
    end
    if (post_id = session.delete(:pending_reaction)) && (post = Post.published.materials.find_by(id: post_id))
      resource.reactions.find_or_create_by!(reactable: post, kind: "useful")
      return material_path(post.rubric.slug, post.slug, anchor: "feedback")
    end

    if (id = session.delete(:pending_comment_reaction)) && (comment = Comment.visible.find_by(id: id)) && comment.post.published?
      resource.reactions.find_or_create_by!(reactable: comment, kind: "useful")
      return discussion_path(comment)
    end

    destination || (resource.admin? ? admin_root_path : account_path)
  end

  private

  def prefetch_request?
    request.headers["X-Sec-Purpose"] == "prefetch" || request.headers["Sec-Purpose"].to_s.include?("prefetch")
  end

  def remember_source
    return unless controller_name == "sessions" && action_name == "new"
    return if session[:user_return_to] || request.referer.blank?

    source = URI.parse(request.referer)
    return unless source.is_a?(URI::HTTP) && source.host == request.host && source.port == request.port && source.scheme == request.scheme
    return if source.path.start_with?("/users/", "/account", "/admin", "//")

    store_location_for(:user, source.request_uri)
  rescue URI::InvalidURIError
    nil
  end

  def redirect_to_discussion(url)
    flash[:discussion_anchor] = url.partition("#").last
    redirect_to url, status: :see_other
  end

  def discussion_path(comment, newest: false)
    post = comment.post
    root = comment.parent || comment
    threads = post.comments.top_level
    order = { created_at: :desc, id: :desc }
    order = { reactions_count: :desc }.merge(order) unless newest
    position = threads.order(order).ids.index(root.id).to_i + 1
    shown = [ params[:shown].to_i, position ].max
    material_path(post.rubric.slug, post.slug, sort: ("new" if newest), shown: (shown if shown > 10),
                  thread: comment.parent_id || params[:thread], anchor: "comment-#{comment.id}")
  end

  def permit_nickname

    devise_parameter_sanitizer.permit(:sign_up, keys: [ :nickname, :consent ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :nickname ])
  end
end
