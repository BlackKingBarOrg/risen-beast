class Topic < ApplicationRecord
  include User::Editable

  PER_PAGE = 25

  before_validation :set_default_attributes, on: :create
  validates :title, presence: true
  validates :user_id, :site_id, :forum_id, presence: true
  validates :body, presence: true, on: :create

  after_create :create_initial_post
  before_update :check_for_moved_forum
  after_update :set_post_forum_id
  before_destroy :count_user_posts_for_counter_cache
  after_destroy :update_cached_forum_and_user_counts

  belongs_to :user
  belongs_to :last_user, class_name: "User", optional: true
  belongs_to :forum, counter_cache: true
  belongs_to :site, counter_cache: true

  has_many :posts, -> { order("posts.created_at") }, dependent: :delete_all
  has_one :recent_post, -> { order("posts.created_at DESC") }, class_name: "Post"

  has_many :voices, -> { distinct }, through: :posts, source: :user

  has_many :monitorships, dependent: :delete_all
  has_many :monitoring_users, -> { where("monitorships.active" => true) },
           through: :monitorships, source: :user

  attr_accessor :body
  # posts_count managed by counter_cache, hits by hit!

  extend FriendlyId
  friendly_id :title, use: [:scoped, :slugged], scope: :forum
  def slug_candidates
    [title]
  end

  def to_s
    title
  end

  def sticky?
    sticky == 1
  end

  def hit!
    self.class.increment_counter :hits, id
  end

  def paged?
    posts_count > PER_PAGE
  end

  def last_page
    [(posts_count.to_f / PER_PAGE.to_f).ceil.to_i, 1].max
  end

  def update_cached_post_fields(post)
    if remaining_post = post.frozen? ? recent_post : post
      self.class.where(id: id).update_all([
        "last_updated_at = ?, last_user_id = ?, last_post_id = ?, posts_count = ?",
        remaining_post.created_at, remaining_post.user_id, remaining_post.id, posts.count
      ])
    else
      destroy
    end
  end

  def to_param
    slug
  end

  def should_generate_new_friendly_id?
    title_changed? || super
  end

  private

  def create_initial_post
    user.reply(self, @body)
    @body = nil
  end

  def set_default_attributes
    self.site_id = forum.site_id if forum_id
    self.sticky ||= 0
    self.last_updated_at ||= Time.now.utc
  end

  def check_for_moved_forum
    old = Topic.find(id)
    @old_forum_id = old.forum_id if old.forum_id != forum_id
    true
  end

  def set_post_forum_id
    return unless @old_forum_id
    posts.update_all(forum_id: forum_id)
    Forum.where(id: @old_forum_id).update_all("posts_count = posts_count - #{posts_count}")
    Forum.where(id: forum_id).update_all("posts_count = posts_count + #{posts_count}")
  end

  def count_user_posts_for_counter_cache
    @cached_posts_count = posts.count
    @user_posts = posts.group_by(&:user_id)
  end

  def update_cached_forum_and_user_counts
    Forum.where(id: forum_id).update_all("posts_count = posts_count - #{@cached_posts_count}")
    Site.where(id: site_id).update_all("posts_count = posts_count - #{@cached_posts_count}")
    @user_posts.each do |user_id, user_posts|
      User.where(id: user_id).update_all("posts_count = posts_count - #{user_posts.size}")
    end
  end
end
