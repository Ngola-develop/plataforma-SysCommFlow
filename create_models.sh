#!/bin/bash

# ===== CRIAÇÃO DE TODOS OS MODELS DO SYSCOMMFLOW =====
echo "📝 Criando todos os models do SysCommFlow..."

# 1. ATUALIZAR USER MODEL
echo "👤 Atualizando User model..."
cat > app/models/user.rb << 'EOF'
class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :stores, dependent: :destroy
  has_many :orders, dependent: :destroy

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

  def customer?
    role == 'customer'
  end

  private

  def set_default_role
    self.role ||= 'customer'
  end
end
EOF

# 2. CRIAR STORE MODEL
echo "🏪 Criando Store model..."
cat > app/models/store.rb << 'EOF'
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
EOF

# 3. CRIAR CATEGORY MODEL
echo "📂 Criando Category model..."
cat > app/models/category.rb << 'EOF'
class Category < ApplicationRecord
  belongs_to :store
  has_many :products, dependent: :destroy

  validates :name, presence: true
  validates :description, presence: true
  validates :name, uniqueness: { scope: :store_id }

  scope :with_products, -> { joins(:products).distinct }
end
EOF

# 4. CRIAR PRODUCT MODEL
echo "📦 Criando Product model..."
cat > app/models/product.rb << 'EOF'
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
EOF

# 5. CRIAR PRICE MODEL
echo "💰 Criando Price model..."
cat > app/models/price.rb << 'EOF'
class Price < ApplicationRecord
  belongs_to :product
  
  validates :amount, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :start_date, presence: true
  
  validate :end_date_after_start_date, if: :end_date?
  validate :no_overlapping_prices
  
  scope :active, -> { where(active: true) }
  scope :current, -> { where('start_date <= ? AND (end_date IS NULL OR end_date >= ?)', Date.current, Date.current) }

  before_validation :set_default_active, on: :create
  
  private

  def set_default_active
    self.active = true if active.nil?
  end
  
  def end_date_after_start_date
    return unless end_date && start_date
    
    if end_date < start_date
      errors.add(:end_date, "deve ser posterior à data de início")
    end
  end

  def no_overlapping_prices
    return unless product_id && start_date

    overlapping = Price.where(product: product, active: true)
                      .where.not(id: id)
                      .where(
                        "(start_date <= ? AND (end_date IS NULL OR end_date >= ?)) OR " \
                        "(start_date <= ? AND (end_date IS NULL OR end_date >= ?))",
                        start_date, start_date,
                        end_date || Date.current + 1000.years, end_date || Date.current + 1000.years
                      )

    if overlapping.exists?
      errors.add(:base, "Existe um preço ativo que se sobrepõe a este período")
    end
  end
end
EOF

# 6. CRIAR ORDER MODEL
echo "📋 Criando Order model..."
cat > app/models/order.rb << 'EOF'
class Order < ApplicationRecord
  belongs_to :user
  belongs_to :store
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :total_amount, presence: true, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[pending confirmed shipped delivered cancelled] }

  scope :recent, -> { order(created_at: :desc) }
  scope :by_status, ->(status) { where(status: status) }

  before_save :calculate_total
  before_validation :set_default_status, on: :create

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

  def calculate_total
    self.total_amount = order_items.sum { |item| item.quantity * item.unit_price }
  end
end
EOF

# 7. CRIAR ORDER_ITEM MODEL
echo "🛒 Criando OrderItem model..."
cat > app/models/order_item.rb << 'EOF'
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
EOF

# 8. ATUALIZAR ABILITY MODEL (CanCanCan)
echo "🛡️ Atualizando Ability model..."
cat > app/models/ability.rb << 'EOF'
class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new # guest user (not logged in)
    
    if user.admin?
      can :manage, :all
    elsif user.store_owner?
      can :manage, Store, user: user
      can :manage, Category do |category|
        category.store.user == user
      end
      can :manage, Product do |product|
        product.store.user == user
      end
      can :manage, Price do |price|
        price.product.store.user == user
      end
      can :read, Order do |order|
        order.store.user == user
      end
    else # customer
      can :read, Store, active: true
      can :read, Category
      can :read, Product, active: true
      can :manage, Order, user: user
      can :create, Order
    end
    
    # Todos podem ver lojas e produtos ativos
    can :read, Store, active: true
    can :read, Product, active: true
    can :read, Category
  end
end
EOF

# 9. CRIAR CONCERNS (opcional, mas útil)
echo "📁 Criando concerns..."
mkdir -p app/models/concerns

cat > app/models/concerns/sluggable.rb << 'EOF'
module Sluggable
  extend ActiveSupport::Concern
  
  included do
    extend FriendlyId
    friendly_id :name, use: :slugged
  end

  def should_generate_new_friendly_id?
    name_changed? || slug.blank?
  end
end
EOF

# 10. VERIFICAR ESTRUTURA CRIADA
echo ""
echo "✅ MODELS CRIADOS COM SUCESSO!"
echo ""
echo "📁 Estrutura de models criada:"
echo "   ✅ User (atualizado)"
echo "   ✅ Store"
echo "   ✅ Category" 
echo "   ✅ Product"
echo "   ✅ Price"
echo "   ✅ Order"
echo "   ✅ OrderItem"
echo "   ✅ Ability (atualizado)"
echo "   ✅ Concerns/Sluggable"
echo ""
echo "🔄 PRÓXIMO PASSO:"
echo "   Execute: rails db:migrate"
echo "   (se ainda não executou as migrations)"
echo ""

# 11. MOSTRAR RELACIONAMENTOS
cat > MODEL_RELATIONSHIPS.md << 'EOF'
# SysCommFlow - Relacionamentos dos Models

## 📊 Estrutura de Relacionamentos

```
User
├── has_many :stores
└── has_many :orders

Store
├── belongs_to :user
├── has_many :categories
├── has_many :products
└── has_many :orders

Category
├── belongs_to :store
└── has_many :products

Product
├── belongs_to :category
├── belongs_to :store
├── has_many :prices
└── has_many :order_items

Price
└── belongs_to :product

Order
├── belongs_to :user
├── belongs_to :store
├── has_many :order_items
└── has_many :products (through: :order_items)

OrderItem
├── belongs_to :order
└── belongs_to :product
```

## 🎯 Funcionalidades dos Models

### User
- Autenticação via Devise
- Roles: customer, store_owner, admin
- Métodos: full_name, store_owner?, admin?, customer?

### Store
- URLs amigáveis via FriendlyId
- Scopes: active, recent
- Validações de email e unicidade

### Product
- Controle de estoque
- Preços históricos
- Scopes: active, in_stock, recent
- Métodos: current_price, available?, in_stock?

### Order
- Estados: pending, confirmed, shipped, delivered, cancelled
- Cálculo automático de total
- Métodos para verificação de status

### Ability (CanCanCan)
- Admin: acesso total
- Store Owner: apenas suas lojas e produtos
- Customer: apenas leitura e seus pedidos
EOF

echo "📖 Documentação de relacionamentos criada: MODEL_RELATIONSHIPS.md"