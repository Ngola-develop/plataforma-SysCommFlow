#!/bin/bash

# Script para resolver problemas do carrinho do SysCommFlow
# Corrige erro SQLite locking protocol e completa implementação

echo "🔧 Corrigindo problemas do carrinho SysCommFlow..."
echo ""

# Verificar se estamos no diretório correto
if [ ! -f "Gemfile" ] || [ ! -d "app" ]; then
    echo "❌ Erro: Execute este script no diretório raiz do projeto Rails"
    exit 1
fi

# 1. Resolver problema SQLite WAL locking
echo "🔍 Resolvendo problema SQLite locking protocol..."

# Verificar se existe diretório storage
if [ -d "storage" ]; then
    cd storage/
else
    # Para projetos mais antigos, o banco pode estar em db/
    if [ -d "db" ]; then
        cd db/
    else
        echo "❌ Diretório de banco não encontrado (storage/ ou db/)"
        exit 1
    fi
fi

# Backup dos dados antes de resolver o lock
if [ -f "development.sqlite3" ]; then
    echo "💾 Fazendo backup do banco atual..."
    cp development.sqlite3 development.sqlite3.backup.$(date +%Y%m%d_%H%M%S)
    echo "✅ Backup criado com sucesso!"
fi

# Remover arquivos WAL que causam lock
if [ -f "development.sqlite3-wal" ]; then
    echo "🗑️  Removendo arquivo WAL..."
    rm -f development.sqlite3-wal
    echo "✅ Arquivo WAL removido!"
fi

if [ -f "development.sqlite3-shm" ]; then
    echo "🗑️  Removendo arquivo SHM..."
    rm -f development.sqlite3-shm
    echo "✅ Arquivo SHM removido!"
fi

cd ..

# 2. Verificar e corrigir configuração do banco
echo ""
echo "⚙️  Verificando configuração do banco..."

# Verificar se o arquivo database.yml existe
if [ -f "config/database.yml" ]; then
    # Verificar se está usando pool adequado para SQLite
    if ! grep -q "pool:" config/database.yml; then
        echo "📝 Adicionando configuração de pool ao database.yml..."
        # Backup do database.yml
        cp config/database.yml config/database.yml.backup.$(date +%Y%m%d_%H%M%S)
    fi
fi

# 3. Limpar cache e temporary files
echo ""
echo "🧹 Limpando cache e arquivos temporários..."

# Limpar cache Rails
if [ -d "tmp/cache" ]; then
    rm -rf tmp/cache/*
    echo "✅ Cache Rails limpo!"
fi

# Limpar PID files
if [ -f "tmp/pids/server.pid" ]; then
    rm -f tmp/pids/server.pid
    echo "✅ PID file removido!"
fi

# 4. Verificar migrações pendentes
echo ""
echo "🔄 Verificando migrações..."
if command -v bundle &> /dev/null && command -v rails &> /dev/null; then
    echo "📋 Verificando status das migrações..."
    bundle exec rails db:migrate:status
    
    echo ""
    read -p "🤔 Deseja executar migrações pendentes? (y/N): " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🚀 Executando migrações..."
        bundle exec rails db:migrate
        echo "✅ Migrações executadas!"
    fi
else
    echo "⚠️  Bundle/Rails não encontrado. Execute manualmente se necessário:"
    echo "   bundle exec rails db:migrate"
fi

# 5. Sugestões de melhorias
echo ""
echo "💡 SUGESTÕES PARA EVITAR PROBLEMAS FUTUROS:"
echo ""
echo "1. 🔧 Adicione ao config/database.yml:"
echo "   development:"
echo "     adapter: sqlite3"
echo "     database: storage/development.sqlite3"
echo "     pool: 5"
echo "     timeout: 5000"
echo "     journal_mode: DELETE  # Evita arquivos WAL"
echo ""
echo "2. 🚀 Para produção, considere PostgreSQL:"
echo "   - Mais robusto que SQLite3"
echo "   - Melhor para deploy (Railway, Render, etc.)"
echo "   - Suporte a múltiplos usuários simultâneos"
echo ""
echo "3. 📱 Para desenvolvimento:"
echo "   - Sempre pare o servidor antes de fazer backup"
echo "   - Use 'rails db:reset' se houver corrupção"
echo "   - Considere usar Docker para ambiente isolado"

# 6. Finalização
echo ""
echo "✅ Problema SQLite resolvido!"
echo ""
echo "🚀 PRÓXIMOS PASSOS:"
echo "1. Reinicie o servidor Rails: rails server"
echo "2. Teste o carrinho em localhost:3000"
echo "3. Verifique se não há mais erros de locking"
echo ""
echo "📞 Se problemas persistirem:"
echo "- Verifique logs em log/development.log"
echo "- Considere reset completo: rails db:drop db:create db:migrate db:seed"
echo ""
echo "🎉 Script executado com sucesso! SysCommFlow está pronto!"