# 🚀 Instruções para Deploy e Revisão

## 📤 Enviar para o Repositório GitHub

### Opção 1: Usando o Script Automático (Recomendado)

```bash
# Execute o script de setup
bash setup_git.sh

# Se necessário, renomeie a branch para main
git branch -M main

# Faça o push inicial
git push -u origin main
```

### Opção 2: Manual

```bash
# 1. Inicializar Git (se ainda não foi feito)
git init

# 2. Adicionar remote
git remote add origin https://github.com/Ngola-develop/plataforma-SysCommFlow.git

# 3. Adicionar todos os arquivos
git add .

# 4. Fazer commit inicial
git commit -m "Initial commit: SysCommFlow MVP Marketplace

- Sistema completo de marketplace multi-loja
- Integração com Stripe para pagamentos
- Sistema de entregas e endereços
- Notificações por email
- Dashboard administrativo
- Interface responsiva
- Pronto para produção"

# 5. Renomear branch para main (se necessário)
git branch -M main

# 6. Fazer push
git push -u origin main
```

## 🔐 Autenticação GitHub

Se for solicitada autenticação:

1. **Personal Access Token (Recomendado)**:
   - Acesse: https://github.com/settings/tokens
   - Gere um novo token com permissões `repo`
   - Use o token como senha ao fazer push

2. **Ou configure SSH**:
   ```bash
   # Gerar chave SSH (se ainda não tiver)
   ssh-keygen -t ed25519 -C "seu_email@exemplo.com"
   
   # Adicionar chave ao GitHub
   cat ~/.ssh/id_ed25519.pub
   # Copie e cole em: https://github.com/settings/keys
   
   # Alterar remote para SSH
   git remote set-url origin git@github.com:Ngola-develop/plataforma-SysCommFlow.git
   ```

## 🌐 Opções de Deploy para Revisão

### Opção 1: GitHub Pages (Para documentação)
Não aplicável para aplicação Rails, mas pode hospedar documentação.

### Opção 2: Render.com (Gratuito)
1. Acesse: https://render.com
2. Conecte seu repositório GitHub
3. Selecione "New Web Service"
4. Configure:
   - Build Command: `bundle install && rails db:migrate`
   - Start Command: `rails server -b 0.0.0.0`
   - Environment: Ruby
   - Add Environment Variables do seu `.env`

### Opção 3: Railway.app (Gratuito)
1. Acesse: https://railway.app
2. Conecte seu repositório GitHub
3. Railway detecta automaticamente Rails
4. Adicione variáveis de ambiente
5. Deploy automático

### Opção 4: Heroku (Pago após free tier)
```bash
# Instalar Heroku CLI
# https://devcenter.heroku.com/articles/heroku-cli

# Login
heroku login

# Criar app
heroku create syscommflow-mvp

# Adicionar PostgreSQL
heroku addons:create heroku-postgresql:mini

# Configurar variáveis de ambiente
heroku config:set STRIPE_PUBLISHABLE_KEY=...
heroku config:set STRIPE_SECRET_KEY=...
# ... outras variáveis

# Deploy
git push heroku main

# Executar migrações
heroku run rails db:migrate
```

### Opção 5: DigitalOcean App Platform
1. Acesse: https://cloud.digitalocean.com/apps
2. Conecte GitHub
3. Selecione o repositório
4. Configure como aplicação Rails
5. Adicione banco de dados PostgreSQL
6. Configure variáveis de ambiente

### Opção 6: Kamal (Self-hosted)
```bash
# Configurar deploy.yml (já está no projeto)
# Editar config/deploy.yml com seus servidores

# Setup inicial
kamal setup

# Deploy
kamal deploy
```

## 📋 Checklist Antes do Deploy

- [ ] ✅ README.md completo e atualizado
- [ ] ✅ .gitignore configurado corretamente
- [ ] ✅ Variáveis de ambiente documentadas
- [ ] ✅ Migrações do banco testadas
- [ ] ✅ Scripts de setup funcionando
- [ ] ✅ Código commitado e push feito
- [ ] ✅ Testes básicos executados
- [ ] ✅ Logs verificados

## 🔗 Link para Revisão

Após fazer push, compartilhe o link do repositório:

**Repositório**: https://github.com/Ngola-develop/plataforma-SysCommFlow

Para deploy em produção, compartilhe também o link da aplicação hospedada.

## 📝 Notas para Revisão

1. **Credenciais de Teste**:
   - Admin: `admin@syscommflow.com` / `admin123`
   - Lojista: `loja@exemplo.com` / `loja123`

2. **Para testar localmente**:
   ```bash
   git clone https://github.com/Ngola-develop/plataforma-SysCommFlow.git
   cd syscommflow
   bundle install
   cp env.example .env
   # Editar .env com credenciais
   rails db:migrate
   rails runner quick_setup.rb
   rails server
   ```

3. **Funcionalidades Principais**:
   - ✅ Sistema multi-loja completo
   - ✅ Carrinho de compras persistente
   - ✅ Pagamentos com Stripe
   - ✅ Sistema de entregas
   - ✅ Emails automáticos
   - ✅ Dashboard administrativo

## 🎯 Próximos Passos Após Push

1. Criar arquivo `.github/workflows/ci.yml` para CI/CD (opcional)
2. Adicionar badges ao README com status do deploy
3. Configurar webhooks do Stripe para produção
4. Configurar domínio personalizado
5. Adicionar monitoramento e logs

---

**Pronto para revisão! 🚀**

