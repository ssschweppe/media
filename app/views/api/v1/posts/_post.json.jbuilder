json.extract! post, :title, :slug, :lead, :kind
json.published_at post.published_at&.iso8601
json.rubric post.rubric&.name
json.category post.category&.name
json.tags post.tags.map(&:name)
json.stages post.stages
json.cover_url request.base_url + ActionController::Base.helpers.asset_path("ui/#{material_image_name(post)}.svg")
json.url post_url(post.slug, format: nil)
