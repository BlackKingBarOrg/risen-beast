class User < ApplicationRecord
  include HtmlFormatting
  include User::States
  include User::Activation
  include User::Posting
  include User::Validation

  formats_attributes :bio

  belongs_to :site, counter_cache: true
  validates :site_id, presence: true

  has_many :posts, -> { order("posts.created_at desc") }
  has_many :topics, -> { order("topics.created_at desc") }

  has_many :moderatorships, dependent: :delete_all
  has_many :forums, through: :moderatorships, source: :forum do
    def moderatable
      select("forums.*, moderatorships.id as moderatorship_id")
    end
  end

  has_many :monitorships, dependent: :delete_all
  has_many :monitored_topics, -> { where("monitorships.active" => true) },
           through: :monitorships, source: :topic

  extend FriendlyId
  friendly_id :login, use: [:scoped, :slugged], scope: :site
  def slug_candidates
    [login]
  end

  # posts_count managed by counter_cache, last_seen_at by seen!

  scope :named_like, ->(name) {
    where("users.display_name like ? or users.login like ?", "#{name}%", "#{name}%")
  }

  def self.prefetch_from(records)
    where(id: records.map(&:user_id).uniq).distinct
  end

  def self.index_from(records)
    prefetch_from(records).index_by(&:id)
  end

  def available_forums
    @available_forums ||= site.ordered_forums - forums
  end

  def moderator_of?(forum)
    !!(admin? || Moderatorship.exists?(user_id: id, forum_id: forum.id))
  end

  def display_name
    n = read_attribute(:display_name)
    n.blank? ? login : n
  end

  alias_method :to_s, :display_name

  def seen!
    now = Time.now.utc
    self.class.where(id: id).update_all(["last_seen_at = ?", now])
    write_attribute :last_seen_at, now
  end

  def to_param
    id.to_s
  end

  def to_xml(options = {})
    options[:except] ||= []
    options[:except] += [:email, :password_digest, :admin]
    super
  end

  def should_generate_new_friendly_id?
    login_changed? || super
  end
end
