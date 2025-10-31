class Product < ApplicationRecord
  belongs_to :category
  belongs_to :store
  has_many :prices, dependent: :destroy
  has_many :order_items, dependent: :destroy

  validates :name, presence: true
  validates :description, presence: true
  validates :stock_quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :image_url, allow_blank: true, format: { with: URI::DEFAULT_PARSER.make_regexp(%w[http https]) }

  scope :active, -> { where(active: true) }
  scope :in_stock, -> { where('stock_quantity > 0') }
  scope :recent, -> { order(created_at: :desc) }

  before_validation :set_default_active, on: :create

  def current_price
    prices.where(active: true)
          .where('start_date <= ?', Date.current)
          .where('end_date IS NULL OR end_date >= ?', Date.current)
          .order(start_date: :desc)
          .first
  end

  def price_amount
    current_price&.amount || 0
  end

  def in_stock?
    stock_quantity > 0
  end

  def available?
    active? && in_stock?
  end

  private

  def set_default_active
    self.active = true if active.nil?
  end
end
