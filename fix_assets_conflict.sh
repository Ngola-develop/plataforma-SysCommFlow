#!/bin/bash

echo "🔧 Corrigindo conflito de assets CSS..."

# Verificar quais arquivos existem
echo "📋 Verificando arquivos de CSS existentes:"
ls -la app/assets/stylesheets/application.*

echo ""
echo "🛠️ Removendo arquivo application.css duplicado..."

# Remover o arquivo .css para manter apenas o .scss
if [ -f "app/assets/stylesheets/application.css" ]; then
    echo "📄 Removendo application.css..."
    rm app/assets/stylesheets/application.css
    echo "✅ application.css removido!"
else
    echo "ℹ️  Arquivo application.css não encontrado"
fi

# Verificar o conteúdo do manifest.js
echo ""
echo "📄 Verificando manifest.js:"
cat app/assets/config/manifest.js

echo ""
echo "🔄 Limpando cache de assets..."
# Limpar cache de assets
rails assets:clobber

echo ""
echo "🔧 Verificando application.scss..."
# Garantir que o application.scss tem o conteúdo correto
if [ -f "app/assets/stylesheets/application.scss" ]; then
    echo "📄 application.scss existe"
    echo "Primeiras linhas:"
    head -5 app/assets/stylesheets/application.scss
else
    echo "❌ application.scss não encontrado! Criando..."
    cat > app/assets/stylesheets/application.scss << 'EOF'
/*
 * This is a manifest file that'll be compiled into application.css, which will include all the files
 * listed below.
 *
 * Any CSS (and SCSS, if configured) file within this directory, lib/assets/stylesheets, or any plugin's
 * vendor/assets/stylesheets directory can be referenced here using a relative path.
 *
 * You're free to add application-wide styles to this file and they'll appear at the bottom of the
 * compiled file so the styles you add here take precedence over styles defined in any other CSS
 * files in this directory. Styles in this file should be added after the last require_* statement.
 * It is generally better to create a new file per style scope.
 *
 *= require_tree .
 *= require_self
 */

// Custom SysCommFlow styles
:root {
  --primary-blue: #0066CC;
  --secondary-blue: #004299;
  --light-blue: #E6F2FF;
  --dark-gray: #2C3E50;
  --light-gray: #F8F9FA;
}

.navbar-brand {
  font-weight: bold;
  color: var(--primary-blue) !important;
}

.btn-primary {
  background-color: var(--primary-blue);
  border-color: var(--primary-blue);
}

.btn-primary:hover {
  background-color: var(--secondary-blue);
  border-color: var(--secondary-blue);
}

.text-primary {
  color: var(--primary-blue) !important;
}

.bg-primary {
  background-color: var(--primary-blue) !important;
}

.hero-section {
  background: linear-gradient(135deg, var(--primary-blue), var(--secondary-blue));
  color: white;
  padding: 80px 0;
}

.store-card {
  transition: transform 0.3s, box-shadow 0.3s;
  border: none;
  box-shadow: 0 2px 15px rgba(0,0,0,0.1);
}

.store-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 8px 30px rgba(0,0,0,0.15);
}

.product-card {
  transition: transform 0.3s;
  border: none;
  box-shadow: 0 2px 10px rgba(0,0,0,0.08);
}

.product-card:hover {
  transform: translateY(-3px);
}

footer {
  background-color: var(--dark-gray);
  color: white;
}
EOF
    echo "✅ application.scss criado!"
fi

echo ""
echo "🔧 Verificando manifest.js..."
# Garantir que o manifest.js está correto
cat > app/assets/config/manifest.js << 'EOF'
//= link_tree ../images
//= link_directory ../stylesheets .css
//= link_directory ../javascripts .js
EOF

echo "✅ manifest.js atualizado!"

echo ""
echo "📦 Pré-compilando assets..."
# Pré-compilar assets
rails assets:precompile

echo ""
echo "🔍 Verificando arquivos finais:"
ls -la app/assets/stylesheets/

echo ""
echo "✅ CORREÇÃO DE ASSETS CONCLUÍDA!"
echo ""
echo "🚀 Agora reinicie o servidor:"
echo "   Ctrl+C (se estiver rodando)"
echo "   rails server"
echo ""
echo "🌐 E acesse novamente:"
echo "   http://localhost:3000"