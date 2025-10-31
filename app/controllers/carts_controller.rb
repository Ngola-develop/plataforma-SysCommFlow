class CartsController < ApplicationController
  before_action :set_cart
  before_action :authenticate_user!, except: [:show, :add_item, :update_item, :remove_item]

  def show
    @cart_items = @cart.cart_items.includes(:product => :store)
  end

  def add_item
    product = Product.find(params[:product_id])
    quantity = params[:quantity].to_i
    quantity = 1 if quantity <= 0

    @cart.add_product(product, quantity)

    respond_to do |format|
      format.html do
        redirect_back(fallback_location: root_path, notice: 'Produto adicionado ao carrinho!')
      end
      format.json do
        render json: {
          success: true,
          message: 'Produto adicionado ao carrinho!',
          cart_count: @cart.total_items,
          cart_total: number_to_currency(@cart.total_amount)
        }
      end
    end
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.html { redirect_back(fallback_location: root_path, alert: 'Produto não encontrado!') }
      format.json { render json: { success: false, message: 'Produto não encontrado!' } }
    end
  end

  def update_item
    product = Product.find(params[:product_id])
    quantity = params[:quantity].to_i

    @cart.update_quantity(product, quantity)

    respond_to do |format|
      format.html do
        redirect_to cart_path, notice: 'Carrinho atualizado!'
      end
      format.json do
        render json: {
          success: true,
          message: 'Carrinho atualizado!',
          cart_count: @cart.total_items,
          cart_total: number_to_currency(@cart.total_amount)
        }
      end
    end
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.html { redirect_back(fallback_location: root_path, alert: 'Produto não encontrado!') }
      format.json { render json: { success: false, message: 'Produto não encontrado!' } }
    end
  end

  def remove_item
    product = Product.find(params[:product_id])
    @cart.remove_product(product)

    respond_to do |format|
      format.html do
        redirect_to cart_path, notice: 'Item removido do carrinho!'
      end
      format.json do
        render json: {
          success: true,
          message: 'Item removido do carrinho!',
          cart_count: @cart.total_items,
          cart_total: number_to_currency(@cart.total_amount)
        }
      end
    end
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.html { redirect_back(fallback_location: root_path, alert: 'Produto não encontrado!') }
      format.json { render json: { success: false, message: 'Produto não encontrado!' } }
    end
  end

  def clear
    @cart.clear!
    redirect_to cart_path, notice: 'Carrinho limpo!'
  end

  private

  def set_cart
    if user_signed_in?
      @cart = current_user.current_cart(session.id)
    else
      @cart = Cart.find_or_create_by(session_id: session.id)
    end
  end
end