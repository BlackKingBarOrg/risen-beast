require "digest/md5"
module ApplicationHelper
  include Pagy::Frontend

  def feed_icon_tag(title, url)
    (@feed_icons ||= []) << { url: url, title: title }
    link_to image_tag("feed-icon.png", size: "14x14", alt: "Subscribe to #{title}"), url
  end

  def search_posts_title
    title = if params[:q].blank?
      I18n.t("txt.recent_posts", default: "Recent Posts")
    else
      I18n.t("txt.searching_for", default: "Searching for") + " '#{params[:q]}'"
    end
    title << " " + I18n.t("txt.by_user", default: "by %{user}", user: @user.display_name) if @user
    title << " " + I18n.t("txt.in_forum", default: "in %{forum}", forum: @forum.name) if @forum
    title
  end

  def topic_title_link(topic, options = {})
    if topic.title =~ /^\[([^\]]{1,15})\]((\s+)\w+.*)/
      content_tag(:span, $1, class: "flag") +
        link_to($2.strip, forum_topic_path(@forum, topic), options)
    else
      link_to(topic.title, forum_topic_path(@forum, topic), options)
    end
  end

  def avatar_for(user, size = 32)
    image_tag "https://www.gravatar.com/avatar/#{Digest::MD5.hexdigest(user.email.downcase)}?rating=PG&size=#{size}", size: "#{size}x#{size}", class: "photo"
  end

  def search_path_for(atom = false)
    options = params[:q].blank? ? {} : { q: params[:q] }
    prefix = if @topic
      options.update(topic_id: @topic, forum_id: @forum)
      :forum_topic
    elsif @forum
      options.update(forum_id: @forum)
      :forum
    elsif @user
      options.update(user_id: @user)
      :user
    else
      :search
    end
    atom ? send("#{prefix}_posts_path", options.merge(format: :atom)) : send("#{prefix}_posts_path", options)
  end

  def for_moderators_of(record, &block)
    moderator_of?(record) && capture(&block)
  end
end
