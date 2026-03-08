require 'rails_helper'

RSpec.describe Forum do
  it "formats description html" do
    f = Forum.new(description: "_bar_")
    expect(f.description_html).to be_nil
    f.send(:format_attributes)
    expect(f.description_html).to include("<em>bar</em>")
  end

  it "lists topics with sticky topics first" do
    site = create(:site)
    forum = create(:forum, site: site)
    user = create(:user, site: site)

    regular_topic = create(:topic, forum: forum, user: user, site: site,
                           title: "Regular", body: "body",
                           last_updated_at: 5.days.ago)
    other_topic = create(:topic, forum: forum, user: user, site: site,
                         title: "Other", body: "body",
                         last_updated_at: 2.days.ago,
                         sticky: 0)
    sticky_topic = create(:topic, forum: forum, user: user, site: site,
                          title: "Sticky", body: "body",
                          last_updated_at: 132.days.ago,
                          sticky: 1)

    expect(forum.topics.reload).to eq([sticky_topic, other_topic, regular_topic])
  end

  it "lists posts by created_at descending" do
    site = create(:site)
    forum = create(:forum, site: site)
    user = create(:user, site: site)
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")

    first_post = topic.posts.first
    second_post = create(:post, topic: topic, forum: forum, user: user, site: site,
                         body: "second", created_at: 2.days.from_now)

    expect(forum.posts.reload).to eq([second_post, first_post])
  end

  it "finds most recent post" do
    site = create(:site)
    forum = create(:forum, site: site)
    user = create(:user, site: site)
    topic = create(:topic, forum: forum, user: user, site: site, body: "body")

    first_post = topic.posts.first
    expect(forum.recent_post).to eq(first_post)
  end

  it "finds most recent topic" do
    site = create(:site)
    forum = create(:forum, site: site)
    user = create(:user, site: site)

    create(:topic, forum: forum, user: user, site: site,
           title: "Older", body: "body", last_updated_at: 5.days.ago)
    newer_topic = create(:topic, forum: forum, user: user, site: site,
                         title: "Newer", body: "body", last_updated_at: 1.day.ago)

    expect(forum.recent_topic).to eq(newer_topic)
  end

  it "finds ordered forums" do
    site = create(:site)
    forum_first = create(:forum, site: site, name: "First")
    forum_second = create(:forum, site: site, name: "Second")

    expect(Forum.ordered.to_a).to eq([forum_first, forum_second])
  end
end
