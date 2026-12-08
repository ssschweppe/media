json.extract! @question, :title, :slug, :body
json.category @question.category&.name
json.stage Post::STAGES[@question.question_detail&.stage]
json.answers @answers do |answer|
  json.extract! answer, :author_name, :body
  json.best answer.best?
end
