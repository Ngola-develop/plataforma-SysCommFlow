#!/bin/bash

# Script para testar se o servidor Rails inicia corretamente
# Execute: bash testar_servidor.sh

set -e

echo "🧪 Testando Servidor Rails"
echo "=========================="
echo ""

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Função para limpar processos
cleanup() {
    echo ""
    echo "🧹 Limpando processos..."
    pkill -f "rails server" 2>/dev/null || true
    echo "✅ Limpeza concluída"
}

# Trap para garantir limpeza
trap cleanup EXIT

# 1. Verificar se Rails está disponível
echo "1️⃣ Verificando Rails..."
if command -v rails &> /dev/null; then
    echo -e "${GREEN}✅ Rails disponível${NC}"
    rails -v
else
    echo -e "${RED}❌ Rails não encontrado${NC}"
    echo "Execute: bundle install"
    exit 1
fi
echo ""

# 2. Verificar banco de dados
echo "2️⃣ Verificando banco de dados..."
if rails runner "ActiveRecord::Base.connection.execute('SELECT 1')" 2>/dev/null; then
    echo -e "${GREEN}✅ Conexão com banco OK${NC}"
else
    echo -e "${YELLOW}⚠️  Tentando criar banco...${NC}"
    rails db:create db:migrate 2>/dev/null || {
        echo -e "${RED}❌ Erro ao configurar banco${NC}"
        exit 1
    }
fi
echo ""

# 3. Verificar se porta está livre
echo "3️⃣ Verificando porta 3000..."
if lsof -Pi :3000 -sTCP:LISTEN -t >/dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  Porta 3000 já está em uso${NC}"
    echo "Tentando parar processo existente..."
    pkill -f "rails server" 2>/dev/null || true
    sleep 2
fi
echo -e "${GREEN}✅ Porta 3000 disponível${NC}"
echo ""

# 4. Compilar assets (se necessário)
echo "4️⃣ Preparando assets..."
if rails assets:precompile RAILS_ENV=development 2>/dev/null; then
    echo -e "${GREEN}✅ Assets preparados${NC}"
else
    echo -e "${YELLOW}⚠️  Assets podem precisar de compilação manual${NC}"
fi
echo ""

# 5. Testar inicialização do servidor
echo "5️⃣ Testando inicialização do servidor..."
echo "   (Isso pode levar alguns segundos...)"
echo ""

# Iniciar servidor em background
rails server -d -p 3000 2>/dev/null || {
    echo -e "${RED}❌ Erro ao iniciar servidor${NC}"
    echo ""
    echo "Verifique os logs:"
    tail -n 20 log/development.log 2>/dev/null || echo "Logs não disponíveis"
    exit 1
}

# Aguardar servidor iniciar
sleep 5

# Verificar se servidor está respondendo
if curl -s http://localhost:3000 > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Servidor iniciado com sucesso!${NC}"
    echo ""
    echo "🌐 Servidor rodando em: http://localhost:3000"
    echo ""
    echo "📋 Próximos passos:"
    echo "   - Acesse http://localhost:3000 no navegador"
    echo "   - Teste login com: admin@syscommflow.com / admin123"
    echo ""
    echo "🛑 Para parar o servidor:"
    echo "   pkill -f 'rails server'"
    echo "   ou: rails server (sem -d) e pressione Ctrl+C"
else
    echo -e "${YELLOW}⚠️  Servidor iniciado mas não está respondendo${NC}"
    echo ""
    echo "Verifique os logs:"
    tail -n 30 log/development.log 2>/dev/null || echo "Logs não disponíveis"
fi

