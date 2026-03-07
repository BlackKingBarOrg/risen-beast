module User::Validation
  extend ActiveSupport::Concern

  included do
    has_secure_password

    before_validation :normalize_login_and_email
    validates :login, presence: true, length: { within: 3..40 }
    validates :email, presence: true, length: { within: 3..100 }
    validates :login, uniqueness: { scope: :site_id }
    validates :email, uniqueness: { scope: :site_id }
    validates :password, length: { within: 4..40 }, if: :password_required?

    before_create :set_first_user_as_admin
  end

  private

  def password_required?
    password_digest.blank? || !password.blank?
  end

  def set_first_user_as_admin
    self.admin = true if site && site.users.count.zero?
  end

  def normalize_login_and_email
    self.login = login.downcase.strip if login
    self.email = email.downcase if email
  end
end
