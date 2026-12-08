json.extract! post, :title, :slug, :lead, :kind
json.published_at post.published_at&.iso8601
json.rubric post.rubric&.name
json.category post.category&.name
json.tags post.tags.map(&:name)
json.stages post.stages
json.cover_url(post.cover.present? ? request.base_url + post.cover.url : nil)
json.url post_url(post.slug, format: nil)
