#!/bin/bash

# Script para verificar se o projeto está pronto para rodar
# Execute: bash verificar_projeto.sh

set -e

echo "🔍 Verificando Projeto SysCommFlow"
echo "=================================="
echo ""

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

ERRORS=0
WARNINGS=0

# Função de verificação
check() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ $1${NC}"
    else
        echo -e "${RED}❌ $1${NC}"
        ERRORS=$((ERRORS + 1))
    fi
}

warn() {
    echo -e "${YELLOW}⚠️  $1${NC}"
    WARNINGS=$((WARNINGS + 1))
}

# 1. Verificar estrutura de diretórios
echo "📁 Verificando estrutura..."
[ -d "app" ] && check "Diretório app existe" || warn "Diretório app não encontrado"
[ -d "config" ] && check "Diretório config existe" || warn "Diretório config não encontrado"
[ -d "db" ] && check "Diretório db existe" || warn "Diretório db não encontrado"
echo ""

# 2. Verificar arquivos essenciais
echo "📄 Verificando arquivos essenciais..."
[ -f "Gemfile" ] && check "Gemfile existe" || warn "Gemfile não encontrado"
[ -f "config/routes.rb" ] && check "Routes configurado" || warn "Routes não encontrado"
[ -f "config/database.yml" ] && check "Database configurado" || warn "Database não configurado"
[ -f "README.md" ] && check "README.md existe" || warn "README.md não encontrado"
echo ""

# 3. Verificar dependências
echo "📦 Verificando dependências..."
if [ -f "Gemfile.lock" ]; then
    check "Gemfile.lock existe (dependências instaladas)"
else
    warn "Gemfile.lock não encontrado (execute: bundle install)"
fi
echo ""

# 4. Verificar banco de dados
echo "🗄️  Verificando banco de dados..."
if [ -f "db/schema.rb" ]; then
    check "Schema do banco existe"
    
    # Verificar se banco foi criado
    if rails runner "ActiveRecord::Base.connection" 2>/dev/null; then
        check "Conexão com banco OK"
        
        # Verificar tabelas essenciais
        TABLES=$(rails runner "puts ActiveRecord::Base.connection.tables.join(',')" 2>/dev/null)
        if [[ $TABLES == *"users"* ]] && [[ $TABLES == *"stores"* ]] && [[ $TABLES == *"products"* ]]; then
            check "Tabelas essenciais existem"
        else
            warn "Algumas tabelas podem estar faltando"
        fi
    else
        warn "Não foi possível conectar ao banco (execute: rails db:create db:migrate)"
    fi
else
    warn "Schema não encontrado (execute: rails db:migrate)"
fi
echo ""

# 5. Verificar .env
echo "⚙️  Verificando configurações..."
if [ -f ".env" ]; then
    check "Arquivo .env existe"
    
    # Verificar se não está usando valores padrão
    if grep -q "pk_test_your_publishable_key_here" .env 2>/dev/null; then
        warn "Stripe ainda não configurado no .env"
    else
        check "Stripe configurado"
    fi
    
    if grep -q "your_email@gmail.com" .env 2>/dev/null; then
        warn "SMTP ainda não configurado no .env"
    else
        check "SMTP configurado"
    fi
else
    warn "Arquivo .env não encontrado (copie de env.example)"
fi
echo ""

# 6. Verificar Git
echo "🔗 Verificando Git..."
if [ -d ".git" ]; then
    check "Repositório Git inicializado"
    
    REMOTE=$(git remote get-url origin 2>/dev/null || echo "")
    if [[ $REMOTE == *"Ngola-develop/plataforma-SysCommFlow"* ]]; then
        check "Remote configurado corretamente"
    else
        warn "Remote não configurado ou incorreto"
    fi
else
    warn "Repositório Git não inicializado"
fi
echo ""

# Resumo
echo "=================================="
if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✅ Projeto pronto para rodar!${NC}"
    echo ""
    echo "Execute: rails server"
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠️  Projeto quase pronto ($WARNINGS avisos)${NC}"
    echo ""
    echo "Revise os avisos acima antes de continuar"
else
    echo -e "${RED}❌ Projeto precisa de correções ($ERRORS erros, $WARNINGS avisos)${NC}"
    echo ""
    echo "Corrija os erros antes de continuar"
fi
echo ""

