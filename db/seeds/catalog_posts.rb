module CatalogPosts
  RUBRICS = { "strike" => "chto-by-my-vykinuli", "hours" => "skolko-stoilo-by", "lens" => "goszakaz-pod-lupoj" }.freeze
  LABELS = { "strike" => "после сокращения", "hours" => "трудозатраты", "lens" => "лишнее" }.freeze
  STAGES = %w[idea in_progress support done].freeze

  def load_seed_file(name)
    YAML.load_file(Rails.root.join("db/seeds", "#{name}.yml"))
  end

  def find_category(slug)
    Category.find_by!(slug: slug) if slug
  end

  def create_rubrics
    load_seed_file("rubrics").each do |data|
      Rubric.find_or_create_by!(slug: data.fetch("slug")) do |rubric|
        rubric.assign_attributes(data)
      end
    end
  end

  def create_catalog_posts
    featured = load_seed_file("featured")
    estimates = YAML.load_file(Rails.root.join("config/estimates.yml"))
    published = Time.current

    (featured.keys | estimates.keys).each_with_index do |slug, index|
      Post.find_or_create_by!(slug: slug) do |post|
        data = featured[slug] || estimates.fetch(slug)
        post.assign_attributes(catalog_attributes(slug, data, estimates[slug]))
        post.stages = [ "choosing", STAGES[index % STAGES.size] ]
        post.published_at = published - index.hours
      end
    end
  end

  def catalog_attributes(slug, data, estimate)
    variant = slug.split("-").first
    rubric = data["rubric"] || RUBRICS.fetch(variant)
    if estimate
      summary = "#{estimate.fetch("value2")}, #{LABELS.fetch(variant)}: #{estimate.fetch("value3")}"
      body = "#{estimate.fetch("body")}\n\n## Как проверить оценку\n\n#{summary}. Запросите разбивку по работам и ставкам."
    else
      body = data.fetch("body")
    end

    {
      title: data.fetch("title"), lead: data["lead"] || summary, status: "published",
      rubric: Rubric.find_by!(slug: rubric), category: find_category(data["category"]),
      body: "#{body}\n\n_Учебный пример. Суммы приведены для иллюстрации._",
      kind: rubric == "testy" ? "interactive" : "article",
      tag_list: [ rubric == "goszakaz-pod-lupoj" ? "госзакупки" : "смета" ]
    }
  end
end
