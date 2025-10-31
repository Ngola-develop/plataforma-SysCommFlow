# ⚡ Quick Start - SysCommFlow

## 🚀 Setup Rápido em 5 Minutos

### 1. Clone e Entre no Diretório
```bash
git clone https://github.com/Ngola-develop/plataforma-SysCommFlow.git
cd syscommflow
```

### 2. Instale Dependências
```bash
bundle install
```

### 3. Configure Variáveis de Ambiente
```bash
cp env.example .env
# Edite o .env com suas credenciais (veja instruções abaixo)
```

### 4. Configure Banco de Dados
```bash
rails db:create
rails db:migrate
rails runner quick_setup.rb
```

### 5. Inicie o Servidor
```bash
rails server
```

Acesse: **http://localhost:3000**

---

## 🔑 Credenciais de Teste

Após executar `rails runner quick_setup.rb`:

- **Admin**: `admin@syscommflow.com` / `admin123`
- **Lojista**: `loja@exemplo.com` / `loja123`

---

## 📤 Enviar para GitHub

```bash
# Execute o script de setup
bash setup_git.sh

# Fazer push
git push -u origin main
```

**Repositório**: https://github.com/Ngola-develop/plataforma-SysCommFlow

---

## 🌐 Deploy Rápido (Para Revisão)

### Render.com (Gratuito - Mais Fácil)
1. Acesse: https://render.com
2. Faça login com GitHub
3. Clique em "New Web Service"
4. Conecte o repositório: `Ngola-develop/plataforma-SysCommFlow`
5. Configure:
   - Build Command: `bundle install && rails db:migrate`
   - Start Command: `rails server -b 0.0.0.0`
6. Adicione variáveis de ambiente do `.env`
7. Deploy!

---

## ⚙️ Configuração Mínima do .env

Para testar localmente, mínimo necessário:

```env
# Stripe (modo teste)
STRIPE_PUBLISHABLE_KEY=pk_test_...
STRIPE_SECRET_KEY=sk_test_...

# App
APP_HOST=localhost:3000
```

Obtenha chaves Stripe em: https://dashboard.stripe.com/test/apikeys

---

## ✅ Checklist

- [ ] Projeto clonado
- [ ] `bundle install` executado
- [ ] `.env` configurado
- [ ] `rails db:migrate` executado
- [ ] `rails runner quick_setup.rb` executado
- [ ] Servidor rodando em http://localhost:3000
- [ ] Login funcionando
- [ ] Código commitado e push feito

---

**Pronto! 🎉**

Para mais detalhes, veja [README.md](README.md) ou [DEPLOY_INSTRUCTIONS.md](DEPLOY_INSTRUCTIONS.md)

