class MaterialsFilter
  ESTIMATES = YAML.load_file(Rails.root.join("config/estimates.yml")).freeze
  ORDER = {
    "strike" => ESTIMATES.keys.grep(/^strike-/),
    "hours" => ESTIMATES.keys.grep(/^hours-/),
    "lens" => ESTIMATES.keys.grep(/^lens-/),
    "layers" => %w[shop-inside security app-server monthly server-zero],
    "quiz" => %w[dentist quiz-app quiz-landing quiz-stage quiz-first quiz-reserve]
  }.freeze

  def initialize(filters, project: nil, match: nil, user: nil)
    @filters = filters
    @project = project
    @match = match
    @user = user || project&.user
  end

  def counts
    scope.joins(:rubric).unscope(:order).group("rubrics.slug").count
  end

  def posts(slug, variant)
    result = scope.includes(:category, :rubric)
    ready = Arel::Nodes::Case.new.when(Post.ready_condition).then(0).else(1)
    result = result.reorder(ready, *result.order_values)
    return result unless slug

    result = result.joins(:rubric).where(rubrics: { slug: slug })
    return result unless @filters.empty?

    # В рубрике своя подборка. Черновики и отсутствующие посты в неё не попадают.
    priority = Arel::Nodes::Case.new(Post.arel_table[:slug])
    order = ORDER.fetch(variant)
    order.each_with_index { |name, index| priority.when(name).then(index) }
    result.reorder(ready, priority.else(order.length), published_at: :desc)
  end

  private

  def scope
    @scope ||= begin
      posts = base_posts
      posts = posts.search(@filters[:q]) if @filters[:q]
      posts = posts.tagged_with(@filters[:tag]) if @filters[:tag]
      if @filters[:type]
        category = Category.find_by!(slug: @filters[:type])
        posts = posts.where(category_id: [ category.id, nil ])
      end
      if @filters[:stage]
        stage = @filters[:stage] == "launched" ? %w[done support] : @filters[:stage]
        posts = posts.where(id: PostStage.where(stage: stage).select(:post_id))
      end
      posts
    end
  end

  def base_posts
    return Post.published.materials.latest unless @filters[:mine] == "1" && @match

    posts = Post.recommended_for(category_id: @match["category_id"], stage: @match["stage"])
    return posts unless @user

    categories = @user.follows.where(followable_type: "Category").select(:followable_id)
    tags = @user.follows.where(followable_type: "ActsAsTaggableOn::Tag").select(:followable_id)
    tagged = ActsAsTaggableOn::Tagging.where(taggable_type: "Post", tag_id: tags).select(:taggable_id)
    subscribed = Post.where(category_id: categories).or(Post.where(id: tagged))
    posts = posts.or(Post.published.materials.where(id: subscribed.select(:id)))
    seen = @user.viewings.select(:post_id)
    priority = Arel::Nodes::Case.new.when(Post.arel_table[:id].in(seen.arel)).then(1).else(0)
    posts.reorder(priority, *posts.order_values)

  end
end
