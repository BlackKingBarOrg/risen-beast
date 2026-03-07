xml.instruct! :xml, version: "1.0"
xml.feed(xmlns: "http://www.w3.org/2005/Atom") do |feed|
  feed.title "Posts for #{[@forum, @topic].compact.join(' > ')}"
  feed.link href: request.url
  feed.updated((@posts.first || @topic || current_site).created_at.to_fs(:rfc3339))
  feed.id request.url
  @posts.each do |post|
    feed.entry do |entry|
      entry.id forum_topic_url(post.topic.forum, post.topic,
                               anchor: dom_id(post))
      entry.title post.topic.to_s
      entry.content post.body
      entry.updated post.updated_at.to_fs(:rfc3339)
      entry.link href: forum_topic_url(post.topic.forum, post.topic,
                                        anchor: dom_id(post))

      entry.author do |author|
        author.name post.user.to_s
      end
    end
  end
end
