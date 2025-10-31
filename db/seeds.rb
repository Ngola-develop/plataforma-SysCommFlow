# Limpar dados existentes
puts "🧹 Limpando dados existentes..."
OrderItem.destroy_all
Order.destroy_all
Price.destroy_all
Product.destroy_all
Category.destroy_all
Store.destroy_all
User.destroy_all

puts "👤 Criando usuários..."
admin = User.create!(
  email: 'admin@syscommflow.com',
  password: 'password',
  first_name: 'Admin',
  last_name: 'SysCommFlow',
  role: 'admin'
)

owner1 = User.create!(
  email: 'techstore@example.com',
  password: 'password',
  first_name: 'João',
  last_name: 'Silva',
  role: 'store_owner'
)

owner2 = User.create!(
  email: 'modastyle@example.com',
  password: 'password',
  first_name: 'Maria',
  last_name: 'Santos',
  role: 'store_owner'
)

customer = User.create!(
  email: 'cliente@example.com',
  password: 'password',
  first_name: 'Ana',
  last_name: 'Costa',
  role: 'customer'
)

puts "🏪 Criando lojas..."
techstore = Store.create!(
  name: 'TechStore Pro',
  description: 'Sua loja completa de tecnologia com os melhores preços e produtos de qualidade.',
  user: owner1,
  email: 'contato@techstore.com',
  phone: '(11) 1234-5678',
  address: 'Rua da Tecnologia, 123 - São Paulo, SP'
)

modastyle = Store.create!(
  name: 'Moda & Style',
  description: 'Moda feminina e masculina com as últimas tendências e preços acessíveis.',
  user: owner2,
  email: 'contato@modastyle.com',
  phone: '(11) 8765-4321',
  address: 'Avenida da Moda, 456 - São Paulo, SP'
)

puts "📂 Criando categorias..."
# TechStore categorias
eletronicos = Category.create!(name: 'Eletrônicos', description: 'Smartphones, tablets e acessórios', store: techstore)
informatica = Category.create!(name: 'Informática', description: 'Computadores, notebooks e periféricos', store: techstore)
games = Category.create!(name: 'Games', description: 'Consoles, jogos e acessórios gamer', store: techstore)

# ModaStyle categorias
feminino = Category.create!(name: 'Moda Feminina', description: 'Roupas e acessórios femininos', store: modastyle)
masculino = Category.create!(name: 'Moda Masculina', description: 'Roupas e acessórios masculinos', store: modastyle)
acessorios = Category.create!(name: 'Acessórios', description: 'Bolsas, carteiras, relógios', store: modastyle)

puts "📦 Criando produtos..."
# TechStore produtos
produtos_tech = [
  {
    name: 'iPhone 15 Pro 128GB',
    description: 'Smartphone Apple iPhone 15 Pro com 128GB de armazenamento, câmera profissional e chip A17 Pro.',
    stock_quantity: 15,
    category: eletronicos,
    store: techstore,
    price: 6999.00
  },
  {
    name: 'Samsung Galaxy S24 256GB',
    description: 'Smartphone Samsung Galaxy S24 com 256GB, câmera de 200MP e inteligência artificial.',
    stock_quantity: 20,
    category: eletronicos,
    store: techstore,
    price: 4999.00
  },
  {
    name: 'Notebook Gamer Acer Nitro 5',
    description: 'Notebook gamer com Intel i5, 16GB RAM, SSD 512GB e placa de vídeo RTX 4050.',
    stock_quantity: 8,
    category: informatica,
    store: techstore,
    price: 3599.00
  },
  {
    name: 'PlayStation 5',
    description: 'Console Sony PlayStation 5 com SSD ultrarrápido e controle DualSense.',
    stock_quantity: 5,
    category: games,
    store: techstore,
    price: 3999.00
  }
]

# ModaStyle produtos
produtos_moda = [
  {
    name: 'Vestido Floral Primavera',
    description: 'Lindo vestido floral perfeito para a primavera, tecido leve e confortável.',
    stock_quantity: 25,
    category: feminino,
    store: modastyle,
    price: 159.90
  },
  {
    name: 'Camisa Social Masculina',
    description: 'Camisa social slim fit, 100% algodão, disponível em várias cores.',
    stock_quantity: 40,
    category: masculino,
    store: modastyle,
    price: 89.90
  },
  {
    name: 'Bolsa de Couro Feminina',
    description: 'Bolsa de couro legítimo com design moderno e compartimentos internos.',
    stock_quantity: 15,
    category: acessorios,
    store: modastyle,
    price: 299.90
  },
  {
    name: 'Jeans Premium Masculino',
    description: 'Calça jeans premium com lavagem especial e corte moderno.',
    stock_quantity: 30,
    category: masculino,
    store: modastyle,
    price: 199.90
  }
]

# Criar produtos e preços
(produtos_tech + produtos_moda).each do |produto_data|
  price = produto_data.delete(:price)
  produto = Product.create!(produto_data)
  Price.create!(
    product: produto,
    amount: price,
    start_date: Date.current,
    active: true
  )
end

puts "✅ Dados criados com sucesso!"
puts "=" * 50
puts "🔐 CONTAS DE TESTE:"
puts "Admin: admin@syscommflow.com / password"
puts "Loja Tech: techstore@example.com / password"
puts "Loja Moda: modastyle@example.com / password"  
puts "Cliente: cliente@example.com / password"
puts "=" * 50
