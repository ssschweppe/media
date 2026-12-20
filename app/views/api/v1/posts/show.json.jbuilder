json.partial! "api/v1/posts/post", post: @post
json.body_html markdown(@post.body)
json.next_posts @post.linked_posts.published.materials, :title, :slug
json.comments @comments do |comment|
  next if comment.hidden?

  json.extract! comment, :author_name, :body
  json.created_at comment.created_at.iso8601
  json.replies comment.replies.reject(&:hidden?) do |reply|
    json.extract! reply, :author_name, :body
    json.created_at reply.created_at.iso8601
  end
end
