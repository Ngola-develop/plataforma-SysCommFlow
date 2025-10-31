class Store < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged

  belongs_to :user
  has_many :categories, dependent: :destroy
  has_many :products, dependent: :destroy
  has_many :orders, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :description, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true

  scope :active, -> { where(active: true) }
  scope :recent, -> { order(created_at: :desc) }

  before_validation :set_default_active, on: :create

  def should_generate_new_friendly_id?
    name_changed? || slug.blank?
  end

  private

  def set_default_active
    self.active = true if active.nil?
  end
end
