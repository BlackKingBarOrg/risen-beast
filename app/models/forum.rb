class Forum < ApplicationRecord
  include HtmlFormatting

  formats_attributes :description

  acts_as_list

  validates :name, presence: true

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
