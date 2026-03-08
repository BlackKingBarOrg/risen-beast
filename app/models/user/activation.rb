module User::Activation
  extend ActiveSupport::Concern

  included do
    after_create :set_first_user_as_activated
  end

  def recently_activated?
    @activated
  end

  def active?
    activation_code.nil? || activation_code.blank?
  end

  # Remember me token support
  def remember_me
    remember_me_until 2.weeks.from_now.utc
  end

  def remember_me_until(time)
    self.remember_token_expires_at = time
    self.remember_token = generate_remember_token
    save(validate: false)
  end

  def remember_token?
    remember_token_expires_at && Time.now.utc < remember_token_expires_at
  end

  def refresh_token
    if remember_token?
      self.remember_token = generate_remember_token
      save(validate: false)
    end
  end

  def forget_me
    self.remember_token_expires_at = nil
    self.remember_token = nil
    save(validate: false)
  end

  private

  def generate_remember_token
    loop do
      token = SecureRandom.urlsafe_base64(48)
      break token unless self.class.exists?(remember_token: token)
    end
  end

  def set_first_user_as_activated
    return unless passive?
    register! && activate! if site.nil? || site.users.count <= 1
  end
end
