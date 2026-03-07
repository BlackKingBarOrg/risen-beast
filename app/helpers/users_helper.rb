module UsersHelper
  def user_count
    count = current_site.users.count
    I18n.t("txt.count_users", count: count, num: number_with_delimiter(count))
  end

  def active_user_count
    count = current_site.users.where("posts_count > 0").count
    I18n.t("txt.count_users_active", count: count, num: number_with_delimiter(count))
  end

  def lurking_user_count
    count = current_site.users.where("posts_count = 0").count
    I18n.t("txt.count_users_lurking", count: count, num: number_with_delimiter(count))
  end

  def link_to_user(user, options = {})
    raise "Invalid user" unless user
    options.reverse_merge!(content_method: :login, title_method: :login, class: :nickname)
    content_text = options.delete(:content_text)
    content_text ||= user.send(options.delete(:content_method))
    options[:title] ||= user.send(options.delete(:title_method))
    link_to content_text, user_path(user), options
  end

  def link_to_login_with_IP(content_text = nil, options = {})
    ip_addr = request.remote_ip
    content_text ||= ip_addr
    options.reverse_merge!(title: ip_addr)
    if tag = options.delete(:tag)
      content_tag tag, content_text, options
    else
      link_to content_text, login_path, options
    end
  end

  def link_to_current_user(options = {})
    if current_user
      link_to_user current_user, options
    else
      content_text = options.delete(:content_text) || "not signed in"
      [:content_method, :title_method].each { |opt| options.delete(opt) }
      link_to_login_with_IP content_text, options
    end
  end
end
