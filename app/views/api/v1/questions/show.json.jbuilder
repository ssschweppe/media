public_title = @question.question_detail&.public_title.presence
json.title public_title || @question.title
json.slug @question.slug
json.body public_title || @question.title
json.category @question.category&.name
json.stage Post::STAGES[@question.question_detail&.stage]
json.answers @answers do |answer|
  json.extract! answer, :author_name, :body
  json.best answer.best?
end
