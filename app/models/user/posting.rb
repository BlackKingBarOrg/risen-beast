module User::Posting
  extend ActiveSupport::Concern

  def post(forum, attributes)
    attributes = attributes.symbolize_keys
    Topic.new(attributes.slice(:title, :body)) do |topic|
      topic.forum = forum
      topic.user = self
      revise_topic(topic, attributes, moderator_of?(forum))
    end
  end

  def reply(topic, body)
    topic.posts.build(body: body).tap do |post|
      post.site = topic.site
      post.forum = topic.forum
      post.user = self
      post.save
    end
  end

  def revise(record, attributes)
    is_moderator = moderator_of?(record.forum)
    return unless record.editable_by?(self, is_moderator)
    case record
    when Topic then revise_topic(record, attributes, is_moderator)
    when Post then record.save
    else raise "Invalid record to revise: #{record.class.name.inspect}"
    end
    record
  end

  private

  def revise_topic(topic, attributes, is_moderator)
    topic.title = attributes[:title] if attributes.key?(:title)
    if is_moderator
      topic.sticky = attributes[:sticky]
      topic.locked = attributes[:locked]
    end
    topic.save
  end
end
