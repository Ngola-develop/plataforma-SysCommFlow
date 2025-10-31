# 🛒 SysCommFlow - Marketplace MVP

**Sistema completo de marketplace com pagamentos, entregas e gestão multi-loja**

[![Ruby](https://img.shields.io/badge/Ruby-3.4.4-red.svg)](https://www.ruby-lang.org/)
[![Rails](https://img.shields.io/badge/Rails-8.0.2-red.svg)](https://rubyonrails.org/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## 📋 Sobre o Projeto

SysCommFlow é um marketplace completo desenvolvido em Ruby on Rails que permite:

- 🏪 **Multi-loja**: Sistema onde múltiplos lojistas podem criar e gerenciar suas lojas
- 🛒 **Carrinho de compras**: Sistema persistente de carrinho com produtos de diferentes lojas
- 💳 **Pagamentos**: Integração completa com Stripe para processamento seguro de pagamentos
- 📦 **Entregas**: Sistema completo de gestão de endereços e entregas
- 📧 **Notificações**: Emails automáticos de confirmação de pedidos
- 👥 **Multi-perfil**: Sistema de usuários com roles (cliente, lojista, admin)
- 📊 **Dashboard**: Painéis administrativos completos

## ✨ Funcionalidades Principais

### Para Clientes
- ✅ Navegação por lojas e produtos
- ✅ Carrinho de compras persistente
- ✅ Finalização de pedidos com endereço de entrega
- ✅ Pagamento seguro via Stripe
- ✅ Acompanhamento de pedidos
- ✅ Histórico de compras

### Para Lojistas
- ✅ Criação e gestão de lojas
- ✅ Gestão de produtos e categorias
- ✅ Controle de estoque
- ✅ Gestão de pedidos
- ✅ Dashboard de vendas

### Para Administradores
- ✅ Dashboard completo com estatísticas
- ✅ Gestão de usuários e lojas
- ✅ Aprovação de lojas
- ✅ Relatórios e métricas

## 🚀 Instalação Rápida

### Pré-requisitos

- Ruby 3.4.4
- Rails 8.0.2
- SQLite3 (desenvolvimento) ou PostgreSQL (produção)
- Node.js e npm
- Git

### Opção 1: Instalação Local (Recomendado para desenvolvimento)

```bash
# 1. Clone o repositório
git clone https://github.com/Ngola-develop/plataforma-SysCommFlow.git
cd syscommflow

# 2. Instale as dependências
bundle install

# 3. Configure as variáveis de ambiente
cp env.example .env
# Edite o .env com suas credenciais

# 4. Configure o banco de dados
rails db:create
rails db:migrate

# 5. Configure dados iniciais (usuários de teste, loja exemplo)
rails runner quick_setup.rb

# 6. Inicie o servidor
rails server
```

Acesse: http://localhost:3000

### Opção 2: Docker (Recomendado para produção)

```bash
# 1. Clone o repositório
git clone https://github.com/Ngola-develop/plataforma-SysCommFlow.git
cd syscommflow

# 2. Configure as variáveis de ambiente
cp env.example .env
# Edite o .env com suas credenciais

# 3. Execute com Docker
docker-compose up --build
```

Acesse: http://localhost:3000

## ⚙️ Configuração

### Variáveis de Ambiente

Crie um arquivo `.env` baseado no `env.example`:

```env
# Stripe Configuration
STRIPE_PUBLISHABLE_KEY=pk_test_sua_chave_aqui
STRIPE_SECRET_KEY=sk_test_sua_chave_aqui
STRIPE_WEBHOOK_SECRET=whsec_seu_webhook_aqui

# Email Configuration
SMTP_ADDRESS=smtp.gmail.com
SMTP_PORT=587
SMTP_DOMAIN=gmail.com
SMTP_USERNAME=seu_email@gmail.com
SMTP_PASSWORD=sua_senha_app

# App Configuration
APP_HOST=localhost:3000
RAILS_MASTER_KEY=sua_master_key_aqui
```

### Configuração do Stripe

1. Crie uma conta em [Stripe Dashboard](https://dashboard.stripe.com)
2. Obtenha suas chaves de teste em: https://dashboard.stripe.com/test/apikeys
3. Configure webhook apontando para: `https://seudominio.com/webhooks/stripe`
4. Selecione eventos: `payment_intent.succeeded` e `payment_intent.payment_failed`
5. Copie o webhook secret para o arquivo `.env`

### Configuração de Email (Gmail)

1. Ative a verificação em duas etapas na sua conta Google
2. Gere uma senha de app: https://myaccount.google.com/apppasswords
3. Use essa senha no campo `SMTP_PASSWORD` do `.env`

## 🧪 Usuários de Teste

Após executar `rails runner quick_setup.rb`, você terá:

- **Admin**: `admin@syscommflow.com` / `admin123`
- **Lojista**: `loja@exemplo.com` / `loja123`
- **Cliente**: Crie sua conta através do registro

## 📦 Estrutura do Projeto

```
syscommflow/
├── app/
│   ├── controllers/     # Controladores da aplicação
│   ├── models/          # Modelos do banco de dados
│   ├── views/           # Views ERB
│   ├── helpers/         # Helpers de view
│   └── mailers/         # Emails
├── config/              # Configurações do Rails
├── db/                  # Migrações e schema
├── public/              # Arquivos estáticos
└── test/                # Testes
```

## 🔧 Tecnologias Utilizadas

- **Backend**: Ruby on Rails 8.0.2
- **Database**: SQLite3 (dev) / PostgreSQL (prod)
- **Autenticação**: Devise
- **Autorização**: CanCanCan
- **Pagamentos**: Stripe
- **Frontend**: Bootstrap 5.3, jQuery
- **Formulários**: Simple Form
- **URLs Amigáveis**: Friendly ID
- **Paginação**: Kaminari

## 📊 Modelos e Relacionamentos

- **User** (cliente, lojista, admin)
  - has_many :stores (se lojista)
  - has_many :orders (se cliente)
  - has_one :cart

- **Store** (loja)
  - belongs_to :user
  - has_many :products
  - has_many :categories
  - has_many :orders

- **Product** (produto)
  - belongs_to :store
  - belongs_to :category
  - has_many :prices
  - has_many :cart_items
  - has_many :order_items

- **Order** (pedido)
  - belongs_to :user
  - belongs_to :store
  - has_many :order_items
  - has_one :payment

- **Cart** (carrinho)
  - belongs_to :user
  - has_many :cart_items

Veja mais detalhes em [MODEL_RELATIONSHIPS.md](MODEL_RELATIONSHIPS.md)

## 🚀 Deploy

### Usando Kamal (Recomendado)

1. Configure o arquivo `config/deploy.yml`
2. Configure secrets em `.kamal/secrets`
3. Execute: `kamal setup`
4. Execute: `kamal deploy`

### Usando Docker

```bash
docker build -t syscommflow .
docker run -p 3000:3000 --env-file .env syscommflow
```

## 🧪 Testes

```bash
# Executar todos os testes
rails test

# Executar testes específicos
rails test test/models/user_test.rb
```

## 📝 Scripts Úteis

- `rails runner quick_setup.rb` - Configura dados iniciais
- `rails db:migrate` - Executa migrações
- `rails db:seed` - Popula banco com dados de exemplo
- `rails console` - Abre console Rails

## 🔒 Segurança

- ✅ HTTPS obrigatório em produção
- ✅ CSRF protection em todos os formulários
- ✅ Autorização com CanCanCan
- ✅ Validação de dados em todos os modelos
- ✅ Stripe PCI compliance para pagamentos
- ✅ Sanitização de inputs

## 📱 Interface

- ✅ Design responsivo (mobile-first)
- ✅ Bootstrap 5.3 para componentes
- ✅ Font Awesome para ícones
- ✅ Animações CSS suaves
- ✅ PWA ready (estrutura preparada)

## 📦 Repositório

**GitHub**: https://github.com/Ngola-develop/plataforma-SysCommFlow

## 🤝 Contribuindo

1. Faça um fork do projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

## 📞 Suporte

Para dúvidas ou problemas:

1. Verifique a documentação em [README_MVP.md](README_MVP.md)
2. Veja o guia rápido em [INSTALACAO_RAPIDA.md](INSTALACAO_RAPIDA.md)
3. Verifique os logs: `rails server` mostra erros detalhados
4. Execute o diagnóstico: `rails runner quick_setup.rb`

## 🎯 Roadmap

### Próximas Funcionalidades
- [ ] Sistema de avaliações e reviews
- [ ] Cupons de desconto
- [ ] Busca avançada com filtros
- [ ] Notificações push
- [ ] App mobile nativo
- [ ] Integração com transportadoras
- [ ] Sistema de afiliados

### Otimizações Futuras
- [ ] Cache Redis para performance
- [ ] CDN para imagens
- [ ] Elasticsearch para busca
- [ ] Background jobs com Sidekiq

## 🎉 Status do MVP

| Funcionalidade | Status |
|---|---|
| Sistema de usuários | ✅ Completo |
| Gestão de lojas | ✅ Completo |
| Gestão de produtos | ✅ Completo |
| Carrinho de compras | ✅ Completo |
| Sistema de pedidos | ✅ Completo |
| Sistema de pagamento | ✅ Completo |
| Sistema de entrega | ✅ Completo |
| Notificações por email | ✅ Completo |
| Interface responsiva | ✅ Completo |
| Dashboard administrativo | ✅ Completo |

---

**Desenvolvido com ❤️ usando Ruby on Rails**
