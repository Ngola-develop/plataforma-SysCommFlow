#!/bin/bash

echo "🔍 Diagnóstico do Sistema de Carrinho SysCommFlow"
echo "================================================"
echo ""

# Verificar se estamos no diretório correto
if [ ! -f "Gemfile" ] || [ ! -d "app" ]; then
    echo "❌ Erro: Execute este script no diretório raiz do projeto Rails"
    exit 1
fi

# 1. Verificar arquivos principais
echo "📁 Verificando arquivos principais:"
files=(
  "config/routes.rb"
  "app/controllers/carts_controller.rb"
  "app/controllers/application_controller.rb"
  "app/models/cart.rb"
  "app/models/cart_item.rb"
  "app/models/user.rb"
  "app/views/carts/show.html.erb"
)

for file in "${files[@]}"; do
  if [ -f "$file" ]; then
    echo "✅ $file - OK"
  else
    echo "❌ $file - MISSING"
  fi
done

echo ""

# 2. Verificar banco de dados
echo "🗃️  Verificando banco de dados:"
db_locations=("storage/development.sqlite3" "db/development.sqlite3")
db_found=false

for db in "${db_locations[@]}"; do
  if [ -f "$db" ]; then
    echo "✅ Banco de dados encontrado: $db"
    size=$(du -h "$db" | cut -f1)
    echo "📊 Tamanho: $size"
    db_found=true
    
    # Verificar arquivos de lock para este banco
    if [ -f "$db-wal" ] || [ -f "$db-shm" ]; then
      echo "⚠️  Arquivos WAL/SHM encontrados - pode causar locking"
      ls -la "$db"*
    else
      echo "✅ Sem arquivos de lock WAL/SHM"
    fi
    break
  fi
done

if [ "$db_found" = false ]; then
  echo "❌ Banco de dados não encontrado"
fi

echo ""

# 3. Verificar gems necessárias
echo "💎 Verificando dependências no Gemfile:"
gems=("sqlite3" "rails" "devise" "bootstrap")
for gem in "${gems[@]}"; do
  if grep -q "$gem" Gemfile; then
    version=$(grep "$gem" Gemfile | head -1)
    echo "✅ $gem - presente ($version)"
  else
    echo "⚠️  $gem - não encontrado"
  fi
done

echo ""

# 4. Verificar processos Rails
echo "🚀 Verificando processos Rails:"
if pgrep -f "rails server" > /dev/null; then
  echo "✅ Servidor Rails está rodando"
  echo "📍 PIDs: $(pgrep -f 'rails server')"
  echo "🌐 Provavelmente em: http://localhost:3000"
else
  echo "❌ Servidor Rails não está rodando"
fi

# Verificar se há PID file órfão
if [ -f "tmp/pids/server.pid" ]; then
  pid=$(cat tmp/pids/server.pid)
  if ! ps -p $pid > /dev/null 2>&1; then
    echo "⚠️  PID file órfão encontrado: tmp/pids/server.pid"
  fi
fi

echo ""

# 5. Verificar migrações
echo "📋 Verificando estrutura de migração:"
migrations=$(ls db/migrate/*cart* 2>/dev/null | wc -l)
if [ $migrations -gt 0 ]; then
  echo "✅ $migrations migrações de carrinho encontradas:"
  ls db/migrate/*cart* 2>/dev/null | while read file; do
    echo "   📄 $(basename "$file")"
  done
else
  echo "❌ Nenhuma migração de carrinho encontrada"
fi

# Verificar outras migrações importantes
echo ""
echo "📋 Verificando outras migrações importantes:"
important_migrations=("user" "product" "store" "order")
for migration in "${important_migrations[@]}"; do
  count=$(ls db/migrate/*"$migration"* 2>/dev/null | wc -l)
  if [ $count -gt 0 ]; then
    echo "✅ $migration - $count migração(ões)"
  else
    echo "❌ $migration - não encontrado"
  fi
done

echo ""

# 6. Testar sintaxe Ruby
echo "🔧 Testando sintaxe dos arquivos principais:"
ruby_files=(
  "app/controllers/carts_controller.rb"
  "app/models/cart.rb"
  "app/models/cart_item.rb"
  "app/models/user.rb"
  "config/routes.rb"
)

for file in "${ruby_files[@]}"; do
  if [ -f "$file" ]; then
    if ruby -c "$file" > /dev/null 2>&1; then
      echo "✅ $file - sintaxe OK"
    else
      echo "❌ $file - erro de sintaxe:"
      ruby -c "$file" | head -5
    fi
  fi
done

echo ""

# 7. Verificar rotas do carrinho
echo "🛣️  Verificando rotas do carrinho:"
if command -v rails &> /dev/null; then
  if bundle exec rails routes | grep -i cart > /dev/null 2>&1; then
    echo "✅ Rotas do carrinho encontradas:"
    bundle exec rails routes | grep -i cart | head -10
  else
    echo "❌ Nenhuma rota do carrinho encontrada"
  fi
else
  echo "⚠️  Rails command não disponível"
fi

echo ""

# 8. Verificar logs recentes
echo "📋 Verificando logs recentes:"
if [ -f "log/development.log" ]; then
  echo "✅ Log de desenvolvimento existe"
  echo "📊 Tamanho: $(du -h log/development.log | cut -f1)"
  
  # Verificar erros recentes
  recent_errors=$(tail -100 log/development.log | grep -i "error\|exception" | wc -l)
  if [ $recent_errors -gt 0 ]; then
    echo "⚠️  $recent_errors erros recentes encontrados no log"
    echo "🔍 Últimos erros:"
    tail -100 log/development.log | grep -i "error\|exception" | tail -3
  else
    echo "✅ Sem erros recentes no log"
  fi
else
  echo "❌ Log de desenvolvimento não encontrado"
fi

echo ""

# 9. Verificar cache e arquivos temporários
echo "🧹 Verificando cache e arquivos temporários:"
cache_dirs=("tmp/cache" "tmp/pids" "log")
for dir in "${cache_dirs[@]}"; do
  if [ -d "$dir" ]; then
    size=$(du -sh "$dir" 2>/dev/null | cut -f1)
    echo "✅ $dir - $size"
  else
    echo "❌ $dir - não existe"
  fi
done

echo ""

# 10. Resumo e diagnóstico final
echo "📊 RESUMO DO DIAGNÓSTICO:"
echo "========================"

# Contar problemas
problems=0
warnings=0

# Verificar arquivos críticos
critical_files=("app/controllers/carts_controller.rb" "app/models/cart.rb" "config/routes.rb")
for file in "${critical_files[@]}"; do
  if [ ! -f "$file" ]; then
    problems=$((problems + 1))
  fi
done

# Verificar banco
if [ "$db_found" = false ]; then
  problems=$((problems + 1))
fi

# Verificar servidor
if ! pgrep -f "rails server" > /dev/null; then
  warnings=$((warnings + 1))
fi

echo "🚨 Problemas críticos: $problems"
echo "⚠️  Avisos: $warnings"

if [ $problems -eq 0 ]; then
  echo "✅ Sistema parece estar funcionando corretamente!"
else
  echo "❌ Sistema tem problemas que precisam ser corrigidos"
fi

echo ""
echo "🏁 Diagnóstico concluído!"
echo ""
echo "📝 PRÓXIMOS PASSOS RECOMENDADOS:"
echo "================================"

if [ $problems -gt 0 ]; then
  echo "🔧 CORREÇÕES NECESSÁRIAS:"
  echo "1. Executar migrações: rails db:migrate"
  echo "2. Verificar arquivos faltantes"
  echo "3. Corrigir erros de sintaxe identificados"
fi

if [ $warnings -gt 0 ]; then
  echo "⚠️  AÇÕES RECOMENDADAS:"
  if ! pgrep -f "rails server" > /dev/null; then
    echo "1. Iniciar servidor: rails server"
  fi
  echo "2. Limpar cache: rails tmp:clear"
  echo "3. Verificar logs: tail -f log/development.log"
fi

echo ""
echo "🌐 TESTES SUGERIDOS:"
echo "1. Acesse: http://localhost:3000/cart"
echo "2. Teste adicionar produto ao carrinho"
echo "3. Verifique logs em tempo real: tail -f log/development.log"
echo ""
echo "🆘 SE PROBLEMAS PERSISTIREM:"
echo "• Para problemas SQLite: ./fix_cart_issues.sh"
echo "• Para reset completo: rails db:reset"
echo "• Para verificar rotas: rails routes | grep cart"
echo ""
echo "💡 TIP: Execute este diagnóstico após qualquer mudança no código!"