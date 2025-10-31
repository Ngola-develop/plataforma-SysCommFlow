#!/bin/bash

# Script completo de setup do SysCommFlow
# Execute: bash setup_completo.sh

set -e

echo "🚀 SysCommFlow - Setup Completo"
echo "================================"
echo ""

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Função para verificar comando
check_command() {
    if command -v $1 &> /dev/null; then
        echo -e "${GREEN}✅ $1 instalado${NC}"
        return 0
    else
        echo -e "${RED}❌ $1 não encontrado${NC}"
        return 1
    fi
}

# Verificar pré-requisitos
echo "📋 Verificando pré-requisitos..."
check_command ruby || { echo "Instale Ruby 3.4.4 primeiro"; exit 1; }
check_command bundle || { echo "Instale bundler: gem install bundler"; exit 1; }
check_command rails || { echo "Rails será instalado via bundle"; }

RUBY_VERSION=$(ruby -v | cut -d' ' -f2)
echo "   Ruby: $RUBY_VERSION"
echo ""

# 1. Instalar dependências
echo "📦 Instalando dependências..."
if bundle install; then
    echo -e "${GREEN}✅ Dependências instaladas${NC}"
else
    echo -e "${RED}❌ Erro ao instalar dependências${NC}"
    exit 1
fi
echo ""

# 2. Configurar .env
echo "⚙️  Configurando variáveis de ambiente..."
if [ ! -f .env ]; then
    if [ -f env.example ]; then
        cp env.example .env
        echo -e "${YELLOW}⚠️  Arquivo .env criado a partir de env.example${NC}"
        echo -e "${YELLOW}⚠️  IMPORTANTE: Edite o .env com suas credenciais reais${NC}"
    else
        echo -e "${RED}❌ Arquivo env.example não encontrado${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✅ Arquivo .env já existe${NC}"
fi
echo ""

# 3. Configurar banco de dados
echo "🗄️  Configurando banco de dados..."
if rails db:create 2>/dev/null; then
    echo -e "${GREEN}✅ Banco de dados criado${NC}"
else
    echo -e "${YELLOW}⚠️  Banco de dados pode já existir${NC}"
fi

if rails db:migrate; then
    echo -e "${GREEN}✅ Migrações executadas${NC}"
else
    echo -e "${RED}❌ Erro ao executar migrações${NC}"
    exit 1
fi
echo ""

# 4. Configurar dados iniciais
echo "🔧 Configurando dados iniciais..."
if rails runner quick_setup.rb; then
    echo -e "${GREEN}✅ Dados iniciais configurados${NC}"
else
    echo -e "${YELLOW}⚠️  Erro ao configurar dados iniciais (pode ser normal se já existirem)${NC}"
fi
echo ""

# 5. Verificar configurações
echo "🔍 Verificando configurações..."
echo ""

# Verificar Stripe
if grep -q "pk_test_your_publishable_key_here" .env 2>/dev/null; then
    echo -e "${YELLOW}⚠️  Stripe não configurado no .env${NC}"
else
    echo -e "${GREEN}✅ Stripe configurado${NC}"
fi

# Verificar SMTP
if grep -q "your_email@gmail.com" .env 2>/dev/null; then
    echo -e "${YELLOW}⚠️  SMTP não configurado no .env${NC}"
else
    echo -e "${GREEN}✅ SMTP configurado${NC}"
fi

echo ""
echo "================================"
echo -e "${GREEN}✅ Setup concluído!${NC}"
echo ""
echo "📋 Próximos passos:"
echo "   1. Edite o arquivo .env com suas credenciais"
echo "   2. Execute: rails server"
echo "   3. Acesse: http://localhost:3000"
echo ""
echo "🔑 Credenciais de teste:"
echo "   Admin: admin@syscommflow.com / admin123"
echo "   Loja: loja@exemplo.com / loja123"
echo ""

