json.questions @questions do |question|
  json.title question.question_detail&.public_title.presence || question.title
  json.slug question.slug
  json.published_at question.published_at&.iso8601
  json.category question.category&.name
  json.stage Post::STAGES[question.question_detail&.stage]
  json.tags question.tags.map(&:name)
  json.answers_count question.answers.reject { |a| a.status == "hidden" }.size
end
