json.name "терракот"
json.description "Медиа-сервис о том, из чего складывается стоимость разработки сайтов и приложений"
json.publisher "IT-бюро Терракот"
json.rubrics @rubrics, :name, :slug, :description
json.stages Post::STAGES do |key, name|
  json.key key
  json.name name
end
