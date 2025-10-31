#!/bin/bash

echo "🚀 COMPLETANDO CONFIGURAÇÃO DO SYSCOMMFLOW..."
echo ""

# 1. CONFIGURAR INITIALIZERS
echo "⚙️ Configurando initializers..."

cat > config/initializers/simple_form_bootstrap.rb << 'EOF'
SimpleForm.setup do |config|
  config.boolean_style = :nested
  config.button_class = 'btn'
  config.default_button_class = 'btn-primary'
  config.default_form_class = 'simple_form'
  config.error_notification_class = 'alert alert-danger'
  config.label_class = 'form-label'
  config.wrapper_mappings = {
    check_boxes: :vertical_collection,
    radio_buttons: :vertical_collection,
    file: :vertical_file,
    boolean: :vertical_boolean
  }
end
EOF

cat > config/initializers/bootstrap.rb << 'EOF'
# Bootstrap Configuration for SysCommFlow
Rails.application.config.assets.precompile += %w(bootstrap.min.js popper.js)
EOF

# 2. CONFIGURAR APPLICATION.RB
echo "📝 Configurando application.rb..."
cat >> config/application.rb << 'EOF'

    # SysCommFlow Configuration
    config.time_zone = 'Brasilia'
    config.i18n.default_locale = 'pt-BR'
    config.i18n.available_locales = ['pt-BR', :en]
EOF

# 3. CRIAR LOCALES PT-BR
echo "🇧🇷 Configurando localização..."
mkdir -p config/locales
cat > config/locales/pt-BR.yml << 'EOF'
pt-BR:
  activerecord:
    models:
      user: "Usuário"
      store: "Loja"
      product: "Produto"
      category: "Categoria"
      price: "Preço"
      order: "Pedido"
    attributes:
      user:
        first_name: "Nome"
        last_name: "Sobrenome"
        email: "E-mail"
        password: "Senha"
        password_confirmation: "Confirmação da Senha"
        role: "Tipo de Conta"
      store:
        name: "Nome da Loja"
        description: "Descrição"
        logo_url: "URL do Logo"
        banner_url: "URL do Banner"
        address: "Endereço"
        phone: "Telefone"
        email: "E-mail"
        active: "Ativa"
      product:
        name: "Nome do Produto"
        description: "Descrição"
        stock_quantity: "Quantidade em Estoque"
        image_url: "URL da Imagem"
        active: "Ativo"
        category_id: "Categoria"
      category:
        name: "Nome da Categoria"
        description: "Descrição"
      price:
        amount: "Valor"
        start_date: "Data de Início"
        end_date: "Data de Fim"
        active: "Ativo"
  simple_form:
    labels:
      defaults:
        email: "E-mail"
        password: "Senha"
        password_confirmation: "Confirme a Senha"
        remember_me: "Lembrar-me"
    placeholders:
      user:
        email: "seu@email.com"
        password: "Mínimo 6 caracteres"
    hints:
      user:
        email: "Usaremos para login e comunicação"
        password: "Deixe em branco se não quiser alterar"
EOF

# 4. CONFIGURAR APPLICATION CONTROLLER
echo "🎮 Configurando Application Controller..."
cat > app/controllers/application_controller.rb << 'EOF'
class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name, :last_name, :role])
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name, :last_name])
  end

  private

  def current_cart
    @current_cart ||= session[:cart] || {}
  end
  helper_method :current_cart

  def cart_total_items
    current_cart.values.sum
  end
  helper_method :cart_total_items
end
EOF

# 5. CRIAR SEEDS COMPLETO
echo "🌱 Criando seeds com dados de teste..."
cat > db/seeds.rb << 'EOF'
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
EOF

# 6. CSS PERSONALIZADO
echo "🎨 Configurando CSS personalizado..."
cat > app/assets/stylesheets/application.css << 'EOF'
/*
 *= require_tree .
 *= require_self
 */

/* SysCommFlow Custom Styles */
:root {
  --primary-blue: #0066CC;
  --secondary-blue: #004299;
  --light-blue: #E6F2FF;
  --dark-gray: #2C3E50;
  --light-gray: #F8F9FA;
}

/* Navbar customizations */
.navbar-brand {
  font-weight: bold;
  color: var(--primary-blue) !important;
}

/* Button customizations */
.btn-primary {
  background-color: var(--primary-blue);
  border-color: var(--primary-blue);
}

.btn-primary:hover {
  background-color: var(--secondary-blue);
  border-color: var(--secondary-blue);
}

/* Hero section */
.hero-section {
  background: linear-gradient(135deg, var(--primary-blue), var(--secondary-blue));
  color: white;
  padding: 80px 0;
}

/* Card animations */
.store-card, .product-card {
  transition: transform 0.3s, box-shadow 0.3s;
  border: none;
  box-shadow: 0 2px 15px rgba(0,0,0,0.1);
}

.store-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 8px 30px rgba(0,0,0,0.15);
}

/* Price display */
.price-display {
  font-size: 1.5rem;
  font-weight: bold;
  color: var(--primary-blue);
}

/* Form improvements */
.form-control:focus {
  border-color: var(--primary-blue);
  box-shadow: 0 0 0 0.2rem rgba(0, 102, 204, 0.25);
}

/* Flash messages */
.alert {
  border: none;
  border-radius: 8px;
}
EOF

# 7. JAVASCRIPT
echo "📱 Configurando JavaScript..."
mkdir -p app/javascript
cat > app/javascript/application.js << 'EOF'
// Entry point for the build script in your package.json
import "@hotwired/turbo-rails"
import "./controllers"
import "bootstrap"

// Auto-hide flash messages
document.addEventListener('DOMContentLoaded', function() {
  setTimeout(function() {
    const alerts = document.querySelectorAll('.alert');
    alerts.forEach(function(alert) {
      if (window.bootstrap) {
        const bsAlert = new bootstrap.Alert(alert);
        bsAlert.close();
      }
    });
  }, 5000);
});
EOF

# 8. HELPERS
echo "🤝 Configurando helpers..."
cat > app/helpers/application_helper.rb << 'EOF'
module ApplicationHelper
  def flash_class(level)
    case level.to_s
    when 'notice' then 'alert-success'
    when 'success' then 'alert-success'  
    when 'error' then 'alert-danger'
    when 'alert' then 'alert-danger'
    when 'warning' then 'alert-warning'
    else 'alert-info'
    end
  end

  def current_user_full_name
    return 'Visitante' unless user_signed_in?
    current_user.full_name
  end

  def format_price(amount)
    return 'Grátis' if amount.zero?
    "R$ #{number_with_precision(amount, precision: 2, delimiter: '.', separator: ',')}"
  end

  def page_title(title = nil)
    base_title = "SysCommFlow - Soluções Tecnológicas"
    return base_title if title.blank?
    "#{title} | #{base_title}"
  end

  def store_status_badge(store)
    if store.active?
      content_tag :span, 'Ativa', class: 'badge bg-success'
    else
      content_tag :span, 'Inativa', class: 'badge bg-danger'
    end
  end
end
EOF

# 9. PAGES CONTROLLER
echo "📄 Criando Pages Controller..."
cat > app/controllers/pages_controller.rb << 'EOF'
class PagesController < ApplicationController
  def about
  end

  def contact
  end
end
EOF

# 10. PÁGINAS ESTÁTICAS
echo "📝 Criando páginas estáticas..."
mkdir -p app/views/pages

cat > app/views/pages/about.html.erb << 'EOF'
<% content_for :title, "Sobre" %>

<div class="container py-5">
  <div class="row justify-content-center">
    <div class="col-lg-8">
      <div class="text-center mb-5">
        <h1 class="fw-bold display-4">Sobre a SysCommFlow</h1>
        <p class="lead text-muted">Conectando lojas e clientes através da tecnologia</p>
      </div>
      
      <div class="card shadow-sm">
        <div class="card-body p-5">
          <h2 class="text-primary mb-4">Nossa Missão</h2>
          <p class="mb-4">
            A SysCommFlow foi criada com o objetivo de democratizar o comércio eletrônico, 
            oferecendo uma plataforma completa e intuitiva para que qualquer pessoa possa 
            criar e gerenciar sua loja online.
          </p>
          
          <h3 class="text-primary mb-3">O que Oferecemos</h3>
          <div class="row">
            <div class="col-md-6 mb-3">
              <div class="d-flex">
                <div class="bg-primary text-white rounded-circle p-2 me-3" style="width: 40px; height: 40px;">
                  <i class="fas fa-store"></i>
                </div>
                <div>
                  <h5>Criação de Lojas</h5>
                  <p class="text-muted">Interface simples para criar e personalizar sua loja online</p>
                </div>
              </div>
            </div>
            <div class="col-md-6 mb-3">
              <div class="d-flex">
                <div class="bg-primary text-white rounded-circle p-2 me-3" style="width: 40px; height: 40px;">
                  <i class="fas fa-box"></i>
                </div>
                <div>
                  <h5>Gestão de Produtos</h5>
                  <p class="text-muted">Cadastre e organize seus produtos por categorias</p>
                </div>
              </div>
            </div>
          </div>
          
          <div class="text-center mt-4">
            <h3 class="text-primary mb-3">Pronto para começar?</h3>
            <%= link_to "Criar Minha Conta", new_user_registration_path, class: "btn btn-primary btn-lg" %>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>
EOF

cat > app/views/pages/contact.html.erb << 'EOF'
<% content_for :title, "Contato" %>

<div class="container py-5">
  <div class="row">
    <div class="col-lg-8 mx-auto">
      <div class="text-center mb-5">
        <h1 class="fw-bold">Entre em Contato</h1>
        <p class="lead text-muted">Estamos aqui para ajudar você!</p>
      </div>
      
      <div class="row">
        <div class="col-md-4 mb-4">
          <div class="card text-center h-100">
            <div class="card-body">
              <div class="bg-primary text-white rounded-circle p-3 mx-auto mb-3" style="width: 60px; height: 60px;">
                <i class="fas fa-envelope"></i>
              </div>
              <h5>E-mail</h5>
              <p class="text-muted">contato@syscommflow.com</p>
            </div>
          </div>
        </div>
        
        <div class="col-md-4 mb-4">
          <div class="card text-center h-100">
            <div class="card-body">
              <div class="bg-primary text-white rounded-circle p-3 mx-auto mb-3" style="width: 60px; height: 60px;">
                <i class="fas fa-phone"></i>
              </div>
              <h5>Telefone</h5>
              <p class="text-muted">(11) 9999-9999</p>
            </div>
          </div>
        </div>
        
        <div class="col-md-4 mb-4">
          <div class="card text-center h-100">
            <div class="card-body">
              <div class="bg-primary text-white rounded-circle p-3 mx-auto mb-3" style="width: 60px; height: 60px;">
                <i class="fas fa-clock"></i>
              </div>
              <h5>Horário</h5>
              <p class="text-muted">Seg-Sex: 9h às 18h</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>
EOF

# 11. EXECUTAR COMANDOS
echo ""
echo "🗄️ Executando migrações e seeds..."
rails db:create
rails db:migrate
rails db:seed

# 12. VERIFICAR INSTALAÇÃO
echo ""
echo "🔍 Verificando se tudo está funcionando..."
if rails runner "puts User.count" > /dev/null 2>&1; then
    echo "✅ Banco de dados funcionando!"
    echo "👥 Usuários criados: $(rails runner "puts User.count")"
    echo "🏪 Lojas criadas: $(rails runner "puts Store.count")"
    echo "📦 Produtos criados: $(rails runner "puts Product.count")"
else
    echo "⚠️ Problemas com o banco de dados"
fi

# 13. INSTRUÇÕES FINAIS
echo ""
echo "🎉 ===== SYSCOMMFLOW CONFIGURADO COM SUCESSO! ====="
echo ""
echo "🚀 PARA INICIAR O SERVIDOR:"
echo "   rails server"
echo ""
echo "🌐 ACESSE NO NAVEGADOR:"
echo "   http://localhost:3000"
echo ""
echo "🔐 CONTAS DE TESTE CRIADAS:"
echo "   Admin: admin@syscommflow.com / password"
echo "   Loja Tech: techstore@example.com / password" 
echo "   Loja Moda: modastyle@example.com / password"
echo "   Cliente: cliente@example.com / password"
echo ""
echo "✅ FUNCIONALIDADES IMPLEMENTADAS:"
echo "   - Sistema de autenticação completo"
echo "   - Marketplace multi-loja"
echo "   - Gestão de produtos e categorias"
echo "   - Interface responsiva com Bootstrap"
echo "   - Dados de teste pré-carregados"
echo ""
echo "💼 PROJETO PRONTO PARA APRESENTAÇÃO!"