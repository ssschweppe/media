class User < ApplicationRecord
  # database_authenticatable: вход по паролю
  # registerable: регистрация читателей
  # lockable: пауза после неверных паролей
  # validatable: проверка формата email и длины пароля
  devise :database_authenticatable, :registerable, :lockable, :validatable, :rememberable

  attr_accessor :consent
  validates :consent, acceptance: { accept: "1", allow_nil: false, message: "Подтвердите согласие" }, if: :registering?
  attr_writer :registering

  def registering?
    @registering
  end

  ROLES = %w[user admin].freeze
  KINDS = %w[customer developer].freeze

  has_many :projects, dependent: :destroy
  has_one :primary_project, -> { where(is_primary: true) }, class_name: "Project", inverse_of: :user

  has_many :posts, foreign_key: :author_id, inverse_of: :author, dependent: :nullify
  has_many :comments, dependent: :nullify
  has_many :answers, dependent: :nullify
  has_many :price_reports, dependent: :nullify
  has_many :reactions, dependent: :destroy
  has_many :collections, dependent: :destroy
  has_many :follows, dependent: :destroy
  has_many :viewings, dependent: :delete_all

  normalizes :nickname, with: ->(nickname) { nickname.strip }

  # nickname_key — строчная копия ника: SQLite не сравнивает кириллицу без учёта регистра
  before_validation { self.nickname_key = nickname&.downcase }

  validates :role, inclusion: { in: ROLES }
  validates :kind, inclusion: { in: KINDS }
  validates :nickname, presence: true, length: { in: 2..30, allow_blank: true }
  validates :bio, length: { maximum: 300 }
  validate :nickname_is_free

  def new_answer
    posts.questions.published.joins(question_detail: :best_answer)
      .where(answers: { status: "visible" }).where("answers.updated_at > ?", feed_seen_at || Time.at(0))
      .where.not(id: viewings.where("viewings.viewed_at >= answers.updated_at").select(:post_id))
      .order("answers.updated_at DESC", id: :desc).first
  end

  def admin?

    role == "admin"
  end

  private

  def nickname_is_free
    return if nickname_key.blank?

    errors.add(:nickname, :taken) if User.where(nickname_key: nickname_key).where.not(id: id).exists?
  end
end
