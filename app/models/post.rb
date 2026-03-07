class Post < ApplicationRecord
  include User::Editable
  include HtmlFormatting

  PER_PAGE = 25

  formats_attributes :body

  belongs_to :user, counter_cache: true
  belongs_to :topic, counter_cache: true
  belongs_to :forum, counter_cache: true
  belongs_to :site, counter_cache: true

  validates :user_id, :site_id, :topic_id, :forum_id, :body, presence: true
  validate :topic_is_not_locked

  after_create :update_cached_fields
  after_destroy :update_cached_fields

  def forum_name
    forum.name
  end

  def self.search(query, options = {})
    scope = all
    scope = scope.where("LOWER(posts.body) LIKE ?", "%#{query}%") if query.present?
    scope = scope.joins("INNER JOIN topics ON posts.topic_id = topics.id INNER JOIN forums AS f ON topics.forum_id = f.id")
                 .select("posts.*, topics.title as topic_title, f.name as forum_name")
                 .order("posts.created_at DESC")
    scope
  end

  private

  def update_cached_fields
    topic.update_cached_post_fields(self)
  end

  def topic_is_not_locked
    return unless new_record? && topic && topic.locked?
    errors.add(:base, "Topic is locked") if topic.posts.count > 0
  end
end
