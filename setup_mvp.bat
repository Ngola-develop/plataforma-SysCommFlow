@echo off
echo 🚀 Configurando SysCommFlow MVP...

echo.
echo 📋 Instruções para configurar o MVP:
echo.
echo 1️⃣ INSTALAR WSL E UBUNTU:
echo    - Abra o PowerShell como Administrador
echo    - Execute: wsl --install
echo    - Reinicie o computador
echo    - Abra o Ubuntu no WSL
echo.
echo 2️⃣ INSTALAR RUBY NO WSL:
echo    - Execute no Ubuntu: sudo apt update
echo    - Execute: sudo apt install -y ruby-full build-essential
echo    - Execute: sudo gem install bundler
echo.
echo 3️⃣ CONFIGURAR O PROJETO:
echo    - Navegue até o projeto: cd /mnt/c/caminho/para/projeto
echo    - Execute: bundle install
echo    - Execute: rails db:migrate
echo.
echo 4️⃣ CONFIGURAR VARIÁVEIS DE AMBIENTO:
echo    - Copie env.example para .env
echo    - Configure suas credenciais do Stripe
echo.
echo 5️⃣ INICIAR O SERVIDOR:
echo    - Execute: rails server
echo    - Acesse: http://localhost:3000
echo.
echo 📞 Precisa de ajuda?
echo    - Verifique o README_MVP.md
echo    - Configure o Stripe em: https://dashboard.stripe.com/test/apikeys
echo.
pause
