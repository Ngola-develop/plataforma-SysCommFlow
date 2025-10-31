class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
  before_action :configure_permitted_parameters, if: :devise_controller?

  rescue_from CanCan::AccessDenied do |exception|
    redirect_to root_path, alert: 'Acesso negado.'
  end

  private

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name, :last_name, :role])
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name, :last_name])
  end

  def ensure_admin
    redirect_to root_path, alert: 'Acesso negado.' unless current_user&.admin?
  end

  def ensure_store_owner
    redirect_to root_path, alert: 'Acesso negado.' unless current_user&.store_owner?
  end

  # Método helper para acessar carrinho em qualquer lugar
  def current_cart
    @current_cart ||= begin
      session_id_string = session.id.to_s
      if user_signed_in?
        current_user.current_cart(session_id_string)
      else
        Cart.find_or_create_by(session_id: session_id_string)
      end
    end
  rescue ActiveRecord::RecordNotFound, ActiveRecord::StatementInvalid => e
    # Se houver erro de banco, cria novo carrinho
    Rails.logger.warn "Cart error: #{e.message}"
    Cart.create!(session_id: session.id.to_s)
  end
  helper_method :current_cart

  def cart_total_items
    current_cart&.total_items || 0
  end
  helper_method :cart_total_items
end