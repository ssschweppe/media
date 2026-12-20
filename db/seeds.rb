require_relative "seeds/catalog_posts"

module Seeds
  extend self
  extend CatalogPosts

  def seed
    ApplicationRecord.transaction do
      admin = create_admin
      create_rubrics
      create_categories
      create_checklist_blocks
      posts = load_seed_file("posts")
      create_posts(posts, admin)
      create_post_links(posts)
      reader = create_demo_reader
      create_comments(reader, admin)
      create_questions(reader, admin)
      create_price_reports
      create_catalog_posts
    end
  end

  def create_admin
    admin = User.find_or_create_by!(email: "admin@example.com") do |user|
      user.assign_attributes(nickname: "Редакция", password: ENV.fetch("ADMIN_PASSWORD"), role: "admin")
    end
    raise "Почта редакции занята другим пользователем" unless admin.admin?

    admin
  end

  def create_categories
    load_seed_file("categories").each do |data|
      Category.find_or_create_by!(slug: data.fetch("slug")) do |category|
        category.assign_attributes(data)
      end
    end
  end

  def create_checklist_blocks
    load_seed_file("checklist_blocks").each_with_index do |data, position|
      ChecklistBlock.find_or_create_by!(code: data.fetch("code")) do |block|
        block.assign_attributes(data.except("category"))
        block.category = find_category(data["category"])
        block.position = position
      end
    end
  end

  def create_posts(posts, admin)
    posts.each do |data|
      slug = data.fetch("slug")
      Post.find_or_create_by!(slug: slug) do |post|
        post.assign_attributes(
          rubric: Rubric.find_by!(slug: data.fetch("rubric")),
          category: find_category(data["category"]),
          title: data.fetch("title"),
          lead: data["lead"],
          status: data.fetch("status"),
          published_at: data["published_at"],
          body: Rails.root.join("db/seeds/posts", "#{slug}.md").read,
          author: admin,
          tag_list: data["tags"],
          stages: data["stages"]
        )
        if data["cover"]
          File.open(Rails.root.join("public/autoupload/post_covers", data["cover"])) do |file|
            post.cover = file
          end
        end
      end
    end
  end

  def create_post_links(posts)
    posts.each do |data|
      post = Post.find_by!(slug: data.fetch("slug"))
      Array(data["next"]).each_with_index do |slug, position|
        linked_post = Post.find_by!(slug: slug)
        PostLink.find_or_create_by!(post: post, linked_post: linked_post) do |link|
          link.position = position
        end
      end
    end
  end

  def create_demo_reader
    reader = User.find_or_create_by!(email: "reader@example.com") do |user|
      user.assign_attributes(nickname: "Ирина", password: SecureRandom.hex(16))
    end
    reader.projects.find_or_create_by!(title: "Сайт пекарни с предзаказом тортов") do |project|
      project.assign_attributes(stage: "idea", budget_unknown: true, category: find_category("internet-magazin"))
    end
    reader
  end

  def create_comments(reader, admin)
    load_seed_file("comments").each do |data|
      post = Post.find_by!(slug: data.fetch("post"))
      comment = create_comment(post, reader, data.fetch("body"))
      create_comment(post, admin, data["reply"], comment) if data["reply"]
    end
  end

  # В ранних версиях комментарии и вопросы из сидов не имели автора.
  def create_comment(post, user, body, parent = nil)
    post.comments.where(user_id: [ user.id, nil ]).find_or_create_by!(body: body, parent: parent) do |comment|
      comment.user = user
    end
  end

  def create_questions(reader, admin)
    questions = Post.where(kind: "question", author_id: [ reader.id, nil ])
    load_seed_file("questions").each do |data|
      question = questions.find_or_create_by!(title: data.fetch("title")) do |post|
        post.assign_attributes(author: reader, status: "published", body: data.fetch("body"),
                               category: find_category(data.fetch("category")), tag_list: data["tags"])
      end
      next unless question.previously_new_record?

      detail = question.create_question_detail!(stage: data["stage"])
      next unless data["answer"]

      answer = question.answers.create!(user: admin, body: data["answer"])
      detail.update!(best_answer: answer)
    end
  end

  def create_price_reports
    load_seed_file("price_reports").each do |data|
      category = find_category(data.fetch("category"))
      data.fetch("reports").each do |budget, weeks|
        PriceReport.find_or_create_by!(category: category, budget_actual: budget, weeks_actual: weeks,
                                      year: 2026, status: "approved", user: nil, project: nil)
      end
    end
  end
end

Seeds.seed
