class Order < ApplicationRecord
  belongs_to :user
  belongs_to :store
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :total_amount, presence: true, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[pending confirmed shipped delivered cancelled] }
  validates :payment_status, inclusion: { in: %w[pending processing completed failed refunded] }
  validates :delivery_address, presence: true, on: :create

  scope :recent, -> { order(created_at: :desc) }
  scope :by_status, ->(status) { where(status: status) }

  before_save :calculate_total_with_delivery
  before_validation :set_default_status, on: :create
  before_validation :set_default_payment_status, on: :create

  def pending?
    status == 'pending'
  end

  def confirmed?
    status == 'confirmed'
  end

  def shipped?
    status == 'shipped'
  end

  def delivered?
    status == 'delivered'
  end

  def cancelled?
    status == 'cancelled'
  end

  def can_be_cancelled?
    %w[pending confirmed].include?(status)
  end

  def payment_pending?
    payment_status == 'pending'
  end

  def payment_completed?
    payment_status == 'completed'
  end

  def payment_failed?
    payment_status == 'failed'
  end

  def total_with_delivery
    total_amount + (delivery_fee || 0)
  end

  def status_color
    case status
    when 'pending' then 'warning'
    when 'confirmed' then 'info'
    when 'shipped' then 'primary'
    when 'delivered' then 'success'
    when 'cancelled' then 'danger'
    else 'secondary'
    end
  end

  private

  def set_default_status
    self.status ||= 'pending'
  end

  def set_default_payment_status
    self.payment_status ||= 'pending'
  end

  def calculate_total_with_delivery
    self.total_amount = order_items.sum { |item| item.quantity * item.unit_price }
    # Adiciona taxa de entrega se não foi definida
    self.delivery_fee ||= calculate_delivery_fee
  end

  def calculate_delivery_fee
    # Taxa básica de entrega - pode ser personalizada por loja
    case total_amount
    when 0..50
      10.00
    when 50..100
      8.00
    else
      5.00
    end
  end
end
