json.questions @questions do |question|
  json.extract! question, :title, :slug
  json.published_at question.published_at&.iso8601
  json.category question.category&.name
  json.stage Post::STAGES[question.question_detail&.stage]
  json.tags question.tags.map(&:name)
  json.answers_count question.answers.reject { |a| a.status == "hidden" }.size
end
