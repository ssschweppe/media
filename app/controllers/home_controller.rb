class HomeController < ApplicationController
  def index
    @project = current_user&.primary_project
    @questions = Post.published.questions.includes(:category, question_detail: :best_answer)
    if @project
      @questions = @questions.order(Arel::Nodes::Case.new.when(Post.arel_table[:category_id].eq(@project.category_id)).then(0).else(1))
    end
    @questions = @questions.useful_first
    @new_answer = current_user&.new_answer
    if @project
      @stage = @project.stage
      match = @project.attributes.slice("category_id", "stage")
      unseen = MaterialsFilter.new({ mine: "1" }, project: @project, match: match).posts(nil, nil)
        .openable.where.not(id: current_user.viewings.select(:post_id))
      @picks = unseen.limit(2).to_a
      @stage_picks = unseen.where(id: PostStage.where(stage: @stage).select(:post_id))
        .where.not(id: @picks.map(&:id)).limit(2).to_a
    else
      pick_by_history_or_stage
    end
    selected = @picks + Array(@stage_picks)
    @latest = Post.published.materials.openable.includes(:rubric).latest
      .where.not(id: selected.map(&:id)).limit(3)
  end

  private

  def pick_by_history_or_stage
    if current_user
      saved = CollectionItem.where(collection: current_user.collections, item_type: "Post").select(:item_id)
      history = Post.published.materials.where(id: saved).or(Post.published.materials.where(id: current_user.viewings.select(:post_id)))
      if history.exists?
        @history = true
        similar = Post.arel_table[:category_id].in(history.select(:category_id).arel)
        candidates = MaterialsFilter.new({}).posts(nil, nil).openable.where.not(id: history.select(:id))
        @picks = candidates.reorder(Arel::Nodes::Case.new.when(similar).then(0).else(1), *candidates.order_values).limit(3)
        return
      end
    end
    chosen = params[:stage].presence_in(%w[idea choosing in_progress launched])
    if chosen
      cookies.signed[match_cookie(:tk_match_stage)] = { value: chosen == "launched" ? "done" : chosen, expires: 180.days.from_now, httponly: true }
    end
    @stage = chosen || cookies.signed[match_cookie(:tk_match_stage)] || guest_match&.dig("stage") || "idea"
    @stage = "launched" if %w[done support].include?(@stage)
    # Сначала точные совпадения. Если их мало, дополняем подборку близкими по теме разборами.
    preferred = {
      "idea" => %w[slova-app construction],
      "choosing" => %w[museum-contract ugadaj-7-zakazov],
      "in_progress" => %w[construction shop-inside],
      "launched" => %w[shop-inside ugadaj-7-zakazov]
    }.fetch(@stage)
    matching = MaterialsFilter.new({ stage: @stage }).posts(nil, nil).openable.pluck(:id)
    candidates = Post.published.materials.openable.includes(:rubric).latest.to_a
    @picks = candidates.sort_by do |post|
      [ matching.include?(post.id) ? 0 : 1, preferred.index(post.slug) || preferred.size ]
    end.first(2)
  end
end
