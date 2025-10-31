class Cart < ApplicationRecord
  belongs_to :user, optional: true
  has_many :cart_items, dependent: :destroy
  has_many :products, through: :cart_items

  before_save :calculate_total

  def add_product(product, quantity = 1)
    cart_item = cart_items.find_by(product: product)
    
    if cart_item
      cart_item.quantity += quantity.to_i
      cart_item.save
    else
      cart_items.create(
        product: product,
        quantity: quantity.to_i,
        unit_price: product.price_amount
      )
    end
    
    reload
  end

  def remove_product(product)
    cart_items.find_by(product: product)&.destroy
    reload
  end

  def update_quantity(product, quantity)
    cart_item = cart_items.find_by(product: product)
    if cart_item
      if quantity.to_i <= 0
        cart_item.destroy
      else
        cart_item.update(quantity: quantity.to_i)
      end
    end
    reload
  end

  def total_items
    cart_items.sum(:quantity)
  end

  def empty?
    cart_items.empty?
  end

  def clear!
    cart_items.destroy_all
    update(total_amount: 0)
  end

  private

  def calculate_total
    self.total_amount = cart_items.sum { |item| item.quantity * item.unit_price }
  end
end