class UserMailer < ApplicationMailer
  def signup_notification(user)
    @user = user
    @url = activate_url(user.activation_code, host: user.site.host)
    mail(to: user.email, subject: "[#{user.site.name}] Please activate your new account")
  end

  def activation(user)
    @user = user
    @url = root_url(host: user.site.host)
    mail(to: user.email, subject: "[#{user.site.name}] Your account has been activated!")
  end
end
