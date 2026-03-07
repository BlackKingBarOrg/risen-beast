module User::States
  extend ActiveSupport::Concern

  included do
    include AASM

    aasm column: "state" do
      state :passive, initial: true
      state :pending, before_enter: :do_activation
      state :active, before_enter: :do_activate
      state :suspended
      state :deleted, before_enter: :do_delete

      event :register do
        transitions from: :passive, to: :pending, guard: :has_password?
      end

      event :activate do
        transitions from: :pending, to: :active
      end

      event :suspend do
        transitions from: [:passive, :pending, :active], to: :suspended, guard: :remove_moderatorships
      end

      event :soft_delete do
        transitions from: [:passive, :pending, :active, :suspended], to: :deleted
      end

      event :unsuspend do
        transitions from: :suspended, to: :active, guard: -> { activated_at.present? }
        transitions from: :suspended, to: :pending, guard: -> { activation_code.present? }
        transitions from: :suspended, to: :passive
      end
    end
  end

  class_methods do
    def authenticate(login, password)
      return nil if login.blank? || password.blank?
      u = where(state: "active", login: login).first
      u&.authenticate(password) || nil
    end
  end

  def do_activation
    self.deleted_at = nil
    self.activation_code = Digest::SHA1.hexdigest(Time.now.to_s.chars.shuffle.join)
    UserMailer.signup_notification(self).deliver_later
  end

  private

  def has_password?
    password_digest.present? || !password.blank?
  end

  def do_delete
    self.deleted_at = Time.now.utc
  end

  def do_activate
    @activated = true
    self.activated_at = Time.now.utc
    self.deleted_at = nil
    self.activation_code = ""
    UserMailer.activation(self).deliver_later
  end

  def remove_moderatorships
    moderatorships.delete_all
    true
  end
end
