class Forum < ApplicationRecord
  include HtmlFormatting

  STATES = %w[public private invitation].freeze

  formats_attributes :description

  acts_as_list

  validates :name, presence: true
  validates :state, inclusion: { in: STATES }

  belongs_to :site

  extend FriendlyId
  friendly_id :name, use: :slugged

  # Counter cache fields managed by Rails

  has_many :topics, -> { order("topics.sticky desc, topics.last_updated_at desc") },
           dependent: :delete_all

  has_many :recent_topics, -> { includes(:user).where(users: { state: "active" }).order("topics.last_updated_at DESC") },
           class_name: "Topic"

  has_one :recent_topic, -> { order("topics.last_updated_at DESC") },
          class_name: "Topic"

  has_many :posts, -> { order("posts.created_at DESC") },
           dependent: :delete_all

  has_one :recent_post, -> { order("posts.created_at DESC") },
          class_name: "Post"

  has_many :moderatorships, dependent: :delete_all
  has_many :moderators, through: :moderatorships, source: :user

  scope :ordered, -> { order(:position) }
  scope :visible_to, ->(user) {
    if user&.admin?
      all
    elsif user
      left_outer_joins(:moderatorships)
        .where("forums.state = ? OR moderatorships.user_id = ?", "public", user.id)
        .distinct
    else
      where(state: "public")
    end
  }

  def visible_to?(user)
    return true if state == "public"
    return true if user&.admin?
    return false unless user

    moderatorships.exists?(user_id: user.id)
  end

  def to_param
    slug
  end

  def to_s
    name
  end

  def should_generate_new_friendly_id?
    name_changed? || super
  end
end
