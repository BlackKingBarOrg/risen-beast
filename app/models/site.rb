class Site < ApplicationRecord
  class UndefinedError < StandardError; end

  has_many :users, -> { where(state: "active") }
  has_many :all_users, class_name: "User"

  has_many :forums
  has_many :topics, through: :forums
  has_many :posts, through: :forums

  validates :name, presence: true
  validates :host, uniqueness: true

  # Counter cache fields updated by Rails automatically; not user-editable via mass assignment

  def host=(value)
    super(value.to_s.downcase)
  end

  def self.main
    @main ||= find_by(host: "")
  end

  def self.find_by_host(name)
    return nil if name.nil?
    name = name.downcase.strip.sub(/\Awww\./, "")
    sites = where("host = ? or host = ?", name, "")
    sites.reject(&:default?).first || sites.first
  end

  def ordered_forums(*args)
    forums.ordered(*args)
  end

  def default?
    host.blank?
  end

  def to_s
    name
  end
end
