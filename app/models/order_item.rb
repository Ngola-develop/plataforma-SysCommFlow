class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :unit_price, presence: true, numericality: { greater_than: 0 }

  before_save :calculate_total_price
  before_validation :set_unit_price, on: :create

  def subtotal
    total_price
  end

  private

  def set_unit_price
    self.unit_price ||= product.price_amount if product
  end

  def calculate_total_price
    self.total_price = quantity * unit_price
  end
end
