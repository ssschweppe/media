class Post < ApplicationRecord
  include ProjectStages

  STATUSES = {
    "draft" => "Черновик",
    "pending" => "На проверке",
    "published" => "Опубликован",
    "rejected" => "Отклонён",
    "archived" => "В архиве"
  }.freeze

  KINDS = {
    "article" => "Статья",
    "interactive" => "Интерактив",
    "case" => "Кейс",
    "question" => "Вопрос читателя"
  }.freeze

  MAX_TAGS = 5

  belongs_to :rubric, optional: true
  belongs_to :category, optional: true
  belongs_to :author, class_name: "User", optional: true

  has_one :case_detail, dependent: :destroy
  has_one :scenario, dependent: :destroy
  has_one :question_detail, dependent: :destroy

  has_many :comments, dependent: :destroy
  has_many :answers, dependent: :destroy
  has_many :reactions, as: :reactable, dependent: :destroy
  has_many :collection_items, as: :item, dependent: :destroy
  has_many :post_stages, dependent: :destroy
  has_many :viewings, dependent: :delete_all

  # «Дальше»: ссылки из этого поста на другие
  has_many :post_links, -> { order(:position) }, dependent: :destroy
  has_many :linked_posts, through: :post_links
  has_many :incoming_links, class_name: "PostLink", foreign_key: :linked_post_id,
                            inverse_of: :linked_post, dependent: :destroy

  acts_as_taggable_on :tags

  mount_uploader :cover, CoverUploader

  validates :title, presence: true
  validates :slug, presence: true, uniqueness: true, format: { with: SLUG_FORMAT, message: :slug_format }
  validates :status, inclusion: { in: STATUSES.keys }
  validates :kind, inclusion: { in: KINDS.keys }
  validates :rubric, presence: { message: :required }, unless: :question?
  validates :category, presence: { message: :required }, if: -> { kind == "case" }
  validates :body, presence: true, if: :published?
  validate :tags_limit

  scope :published, -> { where(status: "published") }
  scope :latest, -> { order(published_at: :desc) }
  # Материалы редакции: всё, кроме вопросов читателей
  scope :materials, -> { where.not(kind: "question") }
  scope :questions, -> { where(kind: "question") }
  scope :discussed, -> { where("posts.comments_count > 0") }
  scope :useful_first, -> { order(reactions_count: :desc, published_at: :desc) }

  before_validation :set_question_slug, if: :question?
  before_save :set_published_at
  before_save :set_search_text

  # Встроенные разборы готовы изначально, у редакционных текстов готовность задаёт автор.
  def self.ready_condition
    arel_table[:card_ready].eq(true).or(arel_table[:slug].in(ExamplesHelper::EXAMPLES.keys))
  end

  scope :openable, -> { published.materials.where(ready_condition) }

  def openable?
    published? && !question? && (card_ready? || ExamplesHelper::EXAMPLES.key?(slug))
  end

  # Материалы категории и общие для всех. Совпадение стадии повышает приоритет.
  def self.recommended_for(category_id: nil, stage: nil)
    posts = published.materials
    posts = posts.where(category_id: [ category_id, nil ]) if category_id.present?

    if STAGES.key?(stage)
      same_stage = PostStage.where(stage: stage).where("post_stages.post_id = posts.id").arel.exists
      posts = posts.order(Arel::Nodes::Case.new.when(same_stage).then(0).else(1))
    end

    posts.latest
  end

  # Поиск по search_text: SQLite сам не приводит кириллицу к нижнему регистру
  def self.search(query)
    where("posts.search_text LIKE ?", "%#{sanitize_sql_like(query.to_s.strip.downcase)}%")
  end

  def published?
    status == "published"
  end

  def question?
    kind == "question"
  end

  def status_name
    STATUSES[status]
  end

  def kind_name
    KINDS[kind]
  end

  def stages
    post_stages.map(&:stage)
  end

  # Для галочек в админке: получает список стадий и приводит к нему post_stages
  def stages=(values)
    wanted = Array(values).compact_blank & STAGES.keys
    self.post_stages = wanted.map { |stage| post_stages.find { |ps| ps.stage == stage } || PostStage.new(stage: stage) }
  end

  private

  # Дата публикации ставится сама, когда пост впервые публикуют
  def set_published_at
    self.published_at ||= Time.current if published?
  end

  def set_search_text
    self.search_text = [ title, lead, body, tag_list.join(" ") ].compact_blank.join(" ").downcase
  end

  def set_question_slug
    self.slug = "vopros-#{SecureRandom.hex(4)}" if slug.blank?
  end

  def tags_limit
    errors.add(:tag_list, :too_many_tags, count: MAX_TAGS) if tag_list.size > MAX_TAGS
  end
end
