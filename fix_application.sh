#!/bin/bash

echo "🔧 Corrigindo config/application.rb..."

# Primeiro, vamos ver o que tem no arquivo
echo "📄 Conteúdo atual do application.rb:"
tail -10 config/application.rb

echo ""
echo "🛠️ Removendo configurações incorretas..."

# Remover as linhas incorretas que foram adicionadas
sed -i '/^config\.time_zone/d' config/application.rb
sed -i '/^config\.i18n\.default_locale/d' config/application.rb  
sed -i '/^config\.i18n\.available_locales/d' config/application.rb

# Criar backup do application.rb atual
cp config/application.rb config/application.rb.backup

# Recriar o application.rb correto
cat > config/application.rb << 'EOF'
require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Syscommflow
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.

    # SysCommFlow Configuration
    config.time_zone = 'Brasilia'
    config.i18n.default_locale = 'pt-BR'
    config.i18n.available_locales = ['pt-BR', :en]
    
    # Configuração para Sprockets
    config.assets.precompile += %w( application.js application.css )
  end
end
EOF

echo "✅ application.rb corrigido!"

# Agora vamos executar as migrações e seeds corretamente
echo ""
echo "🗄️ Executando comandos do banco de dados..."

# Verificar se o banco existe
if rails db:version > /dev/null 2>&1; then
    echo "✅ Banco já existe"
else
    echo "📦 Criando banco..."
    rails db:create
fi

# Executar migrations
echo "🔄 Executando migrações..."
rails db:migrate

# Executar seeds
echo "🌱 Populando com dados de teste..."
rails db:seed

# Verificar se funcionou
echo ""
echo "🔍 Verificando dados criados..."
echo "👥 Usuários: $(rails runner "puts User.count" 2>/dev/null || echo "Erro")"
echo "🏪 Lojas: $(rails runner "puts Store.count" 2>/dev/null || echo "Erro")"
echo "📦 Produtos: $(rails runner "puts Product.count" 2>/dev/null || echo "Erro")"

echo ""
echo "✅ CORREÇÃO APLICADA COM SUCESSO!"
echo ""
echo "🚀 AGORA VOCÊ PODE INICIAR O SERVIDOR:"
echo "   rails server"
echo ""
echo "🌐 E ACESSAR:"
echo "   http://localhost:3000"