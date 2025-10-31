#!/bin/bash

echo "🚀 Configurando SysCommFlow MVP..."

# Verificar se estamos no WSL/Ubuntu
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "✅ Sistema Linux detectado"
    
    # Atualizar pacotes
    echo "📦 Atualizando pacotes do sistema..."
    sudo apt update
    
    # Instalar dependências básicas
    echo "🔧 Instalando dependências..."
    sudo apt install -y curl git build-essential libssl-dev libreadline-dev zlib1g-dev
    
    # Instalar rbenv
    echo "💎 Instalando rbenv (Ruby Version Manager)..."
    curl -fsSL https://github.com/rbenv/rbenv-installer/raw/HEAD/bin/rbenv-installer | bash
    
    # Adicionar rbenv ao PATH
    echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
    echo 'eval "$(rbenv init -)"' >> ~/.bashrc
    source ~/.bashrc
    
    # Instalar Ruby 3.4.4
    echo "💎 Instalando Ruby 3.4.4..."
    rbenv install 3.4.4
    rbenv global 3.4.4
    
    # Instalar Bundler
    echo "📦 Instalando Bundler..."
    gem install bundler
    
    # Instalar dependências do projeto
    echo "📦 Instalando dependências do projeto..."
    bundle install
    
    # Executar migrações
    echo "🗄️ Executando migrações do banco..."
    rails db:migrate
    
    # Criar usuário admin
    echo "👤 Criando usuário administrador..."
    rails runner "
    admin = User.create!(
      email: 'admin@syscommflow.com',
      password: 'admin123',
      password_confirmation: 'admin123',
      first_name: 'Admin',
      last_name: 'SysCommFlow',
      role: 'admin'
    )
    puts '✅ Usuário admin criado: admin@syscommflow.com / admin123'
    "
    
    # Criar loja de exemplo
    echo "🏪 Criando loja de exemplo..."
    rails runner "
    user = User.create!(
      email: 'loja@exemplo.com',
      password: 'loja123',
      password_confirmation: 'loja123',
      first_name: 'João',
      last_name: 'Silva',
      role: 'store_owner'
    )
    
    store = user.stores.create!(
      name: 'Loja Exemplo',
      description: 'Uma loja de exemplo para testar o sistema',
      slug: 'loja-exemplo'
    )
    
    category = store.categories.create!(
      name: 'Eletrônicos',
      description: 'Produtos eletrônicos diversos'
    )
    
    product = store.products.create!(
      name: 'Smartphone Exemplo',
      description: 'Um smartphone moderno com excelentes especificações',
      stock_quantity: 10,
      category: category
    )
    
    product.prices.create!(
      amount: 999.99,
      start_date: Date.current
    )
    
    puts '✅ Loja de exemplo criada com produto'
    "
    
    echo ""
    echo "🎉 MVP configurado com sucesso!"
    echo ""
    echo "📋 Próximos passos:"
    echo "1. Configure o arquivo .env com suas credenciais do Stripe"
    echo "2. Execute: rails server"
    echo "3. Acesse: http://localhost:3000"
    echo ""
    echo "👤 Credenciais de teste:"
    echo "Admin: admin@syscommflow.com / admin123"
    echo "Loja: loja@exemplo.com / loja123"
    echo ""
    
else
    echo "❌ Este script é para sistemas Linux (WSL/Ubuntu)"
    echo "Para Windows, instale o WSL primeiro ou use Docker"
fi
