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
