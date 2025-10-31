# 🚀 Instalação Rápida - SysCommFlow MVP

## Opção 1: Com Docker (Recomendado) ⭐

### Pré-requisitos:
- Docker Desktop instalado
- Git instalado

### Passos:
```bash
# 1. Clone o projeto
git clone <seu-repositorio>
cd syscommflow

# 2. Configure as variáveis de ambiente
cp env.example .env
# Edite o .env com suas credenciais

# 3. Execute com Docker
docker-compose up --build

# 4. Acesse a aplicação
# http://localhost:3000
```

---

## Opção 2: WSL + Ubuntu (Windows)

### Pré-requisitos:
- WSL instalado
- Ubuntu no WSL

### Passos:
```bash
# 1. Instalar Ruby
sudo apt update
sudo apt install -y ruby-full build-essential

# 2. Instalar Bundler
sudo gem install bundler

# 3. Instalar dependências
bundle install

# 4. Executar migrações
rails db:migrate

# 5. Configurar dados iniciais
rails runner quick_setup.rb

# 6. Iniciar servidor
rails server
```

---

## Opção 3: Linux/Mac

### Passos:
```bash
# 1. Instalar dependências do sistema
sudo apt install ruby-full build-essential  # Ubuntu/Debian
# ou
brew install ruby                          # macOS

# 2. Instalar Bundler
gem install bundler

# 3. Instalar dependências do projeto
bundle install

# 4. Executar migrações
rails db:migrate

# 5. Configurar dados iniciais
rails runner quick_setup.rb

# 6. Iniciar servidor
rails server
```

---

## 🔧 Configuração Essencial

### 1. Arquivo .env
```bash
# Copie o arquivo de exemplo
cp env.example .env

# Edite com suas credenciais
nano .env
```

### 2. Credenciais do Stripe
1. Acesse: https://dashboard.stripe.com/test/apikeys
2. Copie as chaves para o .env:
```env
STRIPE_PUBLISHABLE_KEY=pk_test_sua_chave
STRIPE_SECRET_KEY=sk_test_sua_chave
```

### 3. Configuração de Email (Opcional)
```env
SMTP_USERNAME=seu_email@gmail.com
SMTP_PASSWORD=sua_senha_app
```

---

## 🎯 Teste Rápido

Após a instalação, teste o sistema:

### 1. Acesse a aplicação
- URL: http://localhost:3000

### 2. Credenciais de teste
- **Admin**: admin@syscommflow.com / admin123
- **Loja**: loja@exemplo.com / loja123

### 3. Fluxo de teste
1. Crie uma conta como cliente
2. Navegue pela loja de exemplo
3. Adicione produtos ao carrinho
4. Finalize um pedido
5. Teste o pagamento (use cartão de teste do Stripe)

---

## 🚨 Solução de Problemas

### Erro: "bundle command not found"
```bash
gem install bundler
```

### Erro: "rails command not found"
```bash
bundle install
```

### Erro: "database does not exist"
```bash
rails db:create
rails db:migrate
```

### Erro: "permission denied"
```bash
sudo chown -R $USER:$USER .
```

---

## 📞 Suporte

Se encontrar problemas:

1. **Verifique os logs**: `rails server` mostra erros detalhados
2. **Execute o setup**: `rails runner quick_setup.rb`
3. **Verifique o .env**: Credenciais corretas?
4. **Teste com Docker**: Mais estável que instalação local

---

## ✅ Checklist de Instalação

- [ ] Dependências instaladas (`bundle install`)
- [ ] Banco configurado (`rails db:migrate`)
- [ ] Arquivo .env configurado
- [ ] Credenciais do Stripe adicionadas
- [ ] Servidor iniciado (`rails server`)
- [ ] Aplicação acessível em http://localhost:3000
- [ ] Usuários de teste criados
- [ ] Loja de exemplo funcionando

---

## 🎉 Pronto!

Seu marketplace MVP está funcionando! 

**Próximos passos:**
1. Configure um domínio real
2. Configure Stripe em modo produção
3. Configure email em produção
4. Faça backup do banco de dados
5. Configure monitoramento

**Parabéns! 🚀**
