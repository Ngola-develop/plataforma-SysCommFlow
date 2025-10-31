#!/usr/bin/env ruby

puts "🚀 SysCommFlow MVP - Configuração Rápida"
puts "=" * 50

# Verificar se estamos em ambiente Rails
unless defined?(Rails)
  puts "❌ Este script deve ser executado no contexto Rails"
  puts "Execute: rails runner quick_setup.rb"
  exit 1
end

puts "✅ Ambiente Rails detectado"

begin
  puts "\n📦 Verificando dependências..."
  
  # Verificar gems essenciais
  required_gems = ['stripe', 'devise', 'cancancan', 'simple_form']
  missing_gems = []
  
  required_gems.each do |gem_name|
    begin
      require gem_name
      puts "  ✅ #{gem_name}"
    rescue LoadError
      puts "  ❌ #{gem_name} não encontrado"
      missing_gems << gem_name
    end
  end
  
  if missing_gems.any?
    puts "\n❌ Gems faltando: #{missing_gems.join(', ')}"
    puts "Execute: bundle install"
    exit 1
  end
  
  puts "\n🗄️ Verificando banco de dados..."
  
  # Testar conexão com banco
  ActiveRecord::Base.connection.execute("SELECT 1")
  puts "  ✅ Conexão com banco OK"
  
  # Verificar tabelas
  tables = ActiveRecord::Base.connection.tables
  required_tables = ['users', 'stores', 'products', 'orders', 'carts']
  missing_tables = required_tables - tables
  
  if missing_tables.any?
    puts "  ⚠️ Tabelas faltando: #{missing_tables.join(', ')}"
    puts "  Execute: rails db:migrate"
  else
    puts "  ✅ Todas as tabelas existem"
  end
  
  puts "\n👤 Verificando usuários..."
  
  admin_count = User.where(role: 'admin').count
  store_owner_count = User.where(role: 'store_owner').count
  customer_count = User.where(role: 'customer').count
  
  puts "  👑 Admins: #{admin_count}"
  puts "  🏪 Proprietários de loja: #{store_owner_count}"
  puts "  👥 Clientes: #{customer_count}"
  
  if admin_count == 0
    puts "\n🔧 Criando usuário administrador..."
    admin = User.create!(
      email: 'admin@syscommflow.com',
      password: 'admin123',
      password_confirmation: 'admin123',
      first_name: 'Admin',
      last_name: 'SysCommFlow',
      role: 'admin'
    )
    puts "  ✅ Admin criado: #{admin.email}"
  end
  
  puts "\n🏪 Verificando lojas..."
  store_count = Store.count
  puts "  🏪 Lojas: #{store_count}"
  
  if store_count == 0
    puts "\n🔧 Criando loja de exemplo..."
    
    # Criar usuário proprietário de loja
    owner = User.create!(
      email: 'loja@exemplo.com',
      password: 'loja123',
      password_confirmation: 'loja123',
      first_name: 'João',
      last_name: 'Silva',
      role: 'store_owner'
    )
    
    # Criar loja
    store = owner.stores.create!(
      name: 'Loja Exemplo',
      description: 'Uma loja de exemplo para testar o sistema',
      slug: 'loja-exemplo'
    )
    
    # Criar categoria
    category = store.categories.create!(
      name: 'Eletrônicos',
      description: 'Produtos eletrônicos diversos'
    )
    
    # Criar produto
    product = store.products.create!(
      name: 'Smartphone Exemplo',
      description: 'Um smartphone moderno com excelentes especificações',
      stock_quantity: 10,
      category: category
    )
    
    # Criar preço
    product.prices.create!(
      amount: 999.99,
      start_date: Date.current
    )
    
    puts "  ✅ Loja criada: #{store.name}"
    puts "  ✅ Produto criado: #{product.name}"
  end
  
  puts "\n📊 Verificando configurações..."
  
  # Verificar configurações do Stripe
  stripe_configured = ENV['STRIPE_PUBLISHABLE_KEY'].present? && ENV['STRIPE_SECRET_KEY'].present?
  puts "  💳 Stripe: #{stripe_configured ? '✅ Configurado' : '❌ Não configurado'}"
  
  # Verificar configurações de email
  smtp_configured = ENV['SMTP_USERNAME'].present? && ENV['SMTP_PASSWORD'].present?
  puts "  📧 SMTP: #{smtp_configured ? '✅ Configurado' : '❌ Não configurado'}"
  
  puts "\n🎉 Configuração concluída!"
  puts "\n📋 Resumo:"
  puts "  👑 Admin: admin@syscommflow.com / admin123"
  puts "  🏪 Loja: loja@exemplo.com / loja123"
  puts "  🌐 URL: http://localhost:3000"
  
  unless stripe_configured
    puts "\n⚠️ IMPORTANTE: Configure o Stripe para pagamentos funcionarem"
    puts "  1. Crie conta em: https://dashboard.stripe.com/test/apikeys"
    puts "  2. Copie as chaves para o arquivo .env"
  end
  
  unless smtp_configured
    puts "\n⚠️ IMPORTANTE: Configure SMTP para emails funcionarem"
    puts "  1. Configure credenciais de email no arquivo .env"
  end
  
rescue => e
  puts "\n❌ Erro durante configuração:"
  puts "  #{e.message}"
  puts "\n🔧 Soluções:"
  puts "  1. Execute: bundle install"
  puts "  2. Execute: rails db:migrate"
  puts "  3. Verifique o arquivo .env"
end
