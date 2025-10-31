#!/bin/bash

# Script para configurar Git e fazer push inicial
# Execute: bash setup_git.sh

set -e

echo "🚀 Configurando Git para SysCommFlow..."
echo "=========================================="

# Verificar se já é um repositório Git
if [ ! -d .git ]; then
    echo "📦 Inicializando repositório Git..."
    git init
else
    echo "✅ Repositório Git já inicializado"
fi

# Configurar remote (substituir se já existir)
echo "🔗 Configurando remote..."
git remote remove origin 2>/dev/null || true
git remote add origin https://github.com/Ngola-develop/plataforma-SysCommFlow.git

# Verificar configuração do usuário
if [ -z "$(git config user.name)" ]; then
    echo "⚠️  Configurando usuário Git..."
    git config user.name "SysCommFlow Developer"
    git config user.email "dev@syscommflow.com"
fi

# Adicionar todos os arquivos
echo "📝 Adicionando arquivos ao staging..."
git add .

# Fazer commit inicial
echo "💾 Fazendo commit inicial..."
git commit -m "Initial commit: SysCommFlow MVP Marketplace

- Sistema completo de marketplace multi-loja
- Integração com Stripe para pagamentos
- Sistema de entregas e endereços
- Notificações por email
- Dashboard administrativo
- Interface responsiva
- Pronto para produção"

# Mostrar status
echo ""
echo "📊 Status do repositório:"
git status

echo ""
echo "✅ Configuração concluída!"
echo ""
echo "📤 Para fazer push, execute:"
echo "   git push -u origin main"
echo ""
echo "⚠️  Se a branch local for 'master', execute primeiro:"
echo "   git branch -M main"
echo "   git push -u origin main"

