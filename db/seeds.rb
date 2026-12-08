SEEDS_DIR = Rails.root.join("db/seeds")
COVERS_DIR = Rails.root.join("public/autoupload/post_covers")

def seed
  clean_uploads_folder
  create_admin
  create_rubrics
  create_categories
  create_checklist_blocks
  create_posts
  create_post_links
  create_demo_reader
  create_comments
  create_questions
  create_price_reports
end

def clean_uploads_folder
  FileUtils.rm_rf(Rails.root.join("public/uploads"))
  puts "Uploads folder just cleaned"
end

# Пароль только из переменной окружения, в коде его нет
def create_admin
  user = User.create!(email: "admin@example.com", nickname: "Редакция", password: ENV.fetch("ADMIN_PASSWORD"), role: "admin")
  puts "User with id #{user.id} just created"
end

def create_rubrics
  load_seed_file("rubrics").each do |data|
    rubric = Rubric.create!(data)
    puts "Rubric with id #{rubric.id} just created"
  end
end

def create_categories
  load_seed_file("categories").each do |data|
    category = Category.create!(data)
    puts "Category with id #{category.id} just created"
  end
end

def create_checklist_blocks
  load_seed_file("checklist_blocks").each_with_index do |data, position|
    category = data["category"] && Category.find_by!(slug: data.delete("category"))
    block = ChecklistBlock.create!(data.merge("category" => category, "position" => position))
    puts "Checklist block with id #{block.id} just created"
  end
end

def create_posts
  load_seed_file("posts").each do |data|
    post = Post.create!(
      rubric: Rubric.find_by!(slug: data["rubric"]),
      category: data["category"] && Category.find_by!(slug: data["category"]),
      title: data["title"],
      slug: data["slug"],
      lead: data["lead"],
      status: data["status"],
      published_at: data["published_at"],
      body: read_post_body(data["slug"]),
      cover: data["cover"] && File.open(COVERS_DIR.join(data["cover"])),
      author: admin,
      tag_list: data["tags"],
      stages: data["stages"]
    )
    puts "Post with id #{post.id} just created"
  end
end

def create_post_links
  load_seed_file("posts").each do |data|
    Array(data["next"]).each_with_index do |slug, position|
      PostLink.create!(post: find_post(data["slug"]), linked_post: find_post(slug), position: position)
    end
  end
end

# Демо-читатель: от него комментарии, вопрос и «Мой проект». Пароль случайный, входить под ним не нужно
def create_demo_reader
  user = User.create!(email: "reader@example.com", nickname: "Ирина", password: SecureRandom.hex(16))
  user.projects.create!(title: "Сайт пекарни с предзаказом тортов", stage: "idea", budget_unknown: true,
                        category: Category.find_by!(slug: "internet-magazin"))
  puts "Demo reader with id #{user.id} just created"
end

def create_comments
  load_seed_file("comments").each do |data|
    post = find_post(data["post"])
    comment = post.comments.create!(user: reader, body: data["body"])
    post.comments.create!(user: admin, parent: comment, body: data["reply"]) if data["reply"]
    puts "Comment with id #{comment.id} just created"
  end
end

def create_questions
  load_seed_file("questions").each do |data|
    question = Post.create!(kind: "question", status: "published", title: data["title"], body: data["body"],
                            category: Category.find_by!(slug: data["category"]), tag_list: data["tags"],
                            author: reader)
    detail = question.create_question_detail!(stage: data["stage"])
    if data["answer"]
      answer = question.answers.create!(user: admin, body: data["answer"])
      detail.update!(best_answer: answer)
    end
    puts "Question with id #{question.id} just created"
  end
end

# Цифры вымышлены, чтобы показать сравнение. Для настоящей базы нужны записи читателей и открытые данные
def create_price_reports
  load_seed_file("price_reports").each do |data|
    category = Category.find_by!(slug: data["category"])
    data["reports"].each do |budget, weeks|
      PriceReport.create!(category: category, budget_actual: budget, weeks_actual: weeks,
                          year: 2026, status: "approved")
    end
    puts "#{data["reports"].size} price reports for «#{category.name}» just created"
  end
end

def admin
  User.find_by!(email: "admin@example.com")
end

def reader
  User.find_by!(email: "reader@example.com")
end

def find_post(slug)
  Post.find_by!(slug: slug)
end

def load_seed_file(name)
  YAML.load_file(SEEDS_DIR.join("#{name}.yml"))
end

def read_post_body(slug)
  path = SEEDS_DIR.join("posts", "#{slug}.md")
  raise "Нет текста для поста «#{slug}»: создайте файл db/seeds/posts/#{slug}.md" unless path.exist?

  path.read
end

seed
