class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :stores, dependent: :destroy
  has_many :orders, dependent: :destroy
  has_many :carts, dependent: :destroy

  validates :first_name, :last_name, presence: true
  validates :role, inclusion: { in: %w[customer store_owner admin] }

  before_validation :set_default_role, on: :create

  def full_name
    "#{first_name} #{last_name}"
  end

  def store_owner?
    role == 'store_owner'
  end

  def admin?
    role == 'admin'
  end

  def current_cart(session_id = nil)
    if id && session_id
      carts.find_or_create_by(session_id: session_id.to_s) do |cart|
        cart.session_id = session_id.to_s
      end
    else
      # Fallback: criar um carrinho temporário
      Cart.find_or_create_by(session_id: session_id.to_s) if session_id
    end
  rescue ActiveRecord::RecordInvalid, ActiveRecord::StatementInvalid
    # Se houver erro, criar novo carrinho
    Cart.create!(user: self, session_id: session_id.to_s) if session_id
  end

  def customer?
    role == 'customer'
  end

  private

  def set_default_role
    self.role ||= 'customer'
  end
end