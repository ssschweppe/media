# Дополнительные примеры можно загрузить отдельно в уже заполненную базу.
YAML.load_file(Rails.root.join("db/seeds/rubrics.yml")).each do |attributes|
  Rubric.find_or_create_by!(slug: attributes.fetch("slug")) { |rubric| rubric.assign_attributes(attributes) }
end

rubrics = { "strike" => "chto-by-my-vykinuli", "hours" => "skolko-stoilo-by", "lens" => "goszakaz-pod-lupoj" }
featured = YAML.load_file(Rails.root.join("db/seeds/featured.yml"))
estimates = YAML.load_file(Rails.root.join("config/estimates.yml"))
published = Time.current
(featured.keys | estimates.keys).each_with_index do |slug, index|
  data = featured[slug] || estimates.fetch(slug)
  variant = slug.split("-").first
  rubric = data["rubric"] || rubrics.fetch(variant)
  if estimates.key?(slug)
    estimate = estimates.fetch(slug)
    label = { "strike" => "после сокращения", "hours" => "трудозатраты", "lens" => "лишнее" }.fetch(variant)
    sum = "#{estimate.fetch("value2")}, #{label}: #{estimate.fetch("value3")}"
    body = "#{estimate.fetch("body")}\n\n## Как проверить оценку\n\n#{sum}. Запросите разбивку по работам и ставкам."
  else
    body = data.fetch("body")
  end
  Post.find_or_create_by!(slug: slug) do |post|
    post.assign_attributes(
      title: data.fetch("title"), lead: data["lead"] || sum, status: "published",
      rubric: Rubric.find_by!(slug: rubric),
      category: data["category"] && Category.find_by!(slug: data["category"]),
      body: "#{body}\n\n_Учебный пример. Суммы приведены для иллюстрации._",
      kind: rubric == "testy" ? "interactive" : "article",
      tag_list: [ rubric == "goszakaz-pod-lupoj" ? "госзакупки" : "смета" ],
      stages: [ "choosing", %w[idea in_progress support done][index % 4] ],
      published_at: published - index.hours
    )
  end
end
