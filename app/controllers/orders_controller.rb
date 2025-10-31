class OrdersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_order, only: [:show, :cancel]
  load_and_authorize_resource

  def index
    @orders = current_user.orders.recent.includes(:store, :order_items)
    @orders = @orders.by_status(params[:status]) if params[:status].present?
  end

  def show
    @order_items = @order.order_items.includes(:product)
  end

  def new
    redirect_to cart_path, alert: 'Seu carrinho está vazio.' if current_cart.empty?
    
    @order = Order.new
    @cart_items = []
    @stores = {}
    
    # Organiza itens do carrinho por loja
    current_cart.each do |product_id, quantity|
      product = Product.find_by(id: product_id)
      next unless product
      
      @stores[product.store] ||= []
      @stores[product.store] << {
        product: product,
        quantity: quantity,
        total: product.price_amount * quantity
      }
      
      @cart_items << {
        product: product,
        quantity: quantity,
        total: product.price_amount * quantity
      }
    end
    
    @cart_total = @cart_items.sum { |item| item[:total] }
    
    # Se há apenas uma loja, pode finalizar direto
    if @stores.size == 1
      @target_store = @stores.keys.first
    else
      # Se há múltiplas lojas, mostra info
      flash.now[:info] = 'Seu carrinho contém produtos de múltiplas lojas. Você precisa fazer pedidos separados para cada loja.'
    end
  end

  def create
    @store = Store.find(params[:store_id]) if params[:store_id]
    
    if @store.nil? && multiple_stores_in_cart?
      redirect_to new_order_path, alert: 'Selecione uma loja para finalizar o pedido.'
      return
    end

    # Se não foi especificada loja mas há apenas uma no carrinho
    @store ||= get_single_store_from_cart
    
    if @store.nil?
      redirect_to cart_path, alert: 'Erro ao processar o pedido.'
      return
    end

    @order = Order.new(
      user: current_user,
      store: @store,
      status: 'pending',
      delivery_address: params[:delivery_address],
      delivery_city: params[:delivery_city],
      delivery_state: params[:delivery_state],
      delivery_zipcode: params[:delivery_zipcode],
      delivery_phone: params[:delivery_phone]
    )

    begin
      ActiveRecord::Base.transaction do
        # Cria os itens do pedido apenas para produtos da loja selecionada
        cart_items_for_store = get_cart_items_for_store(@store)
        
        if cart_items_for_store.empty?
          raise StandardError, 'Nenhum produto encontrado para esta loja.'
        end

        cart_items_for_store.each do |product_id, quantity|
          product = Product.find(product_id)
          
          # Verifica se o produto está disponível
          if !product.available? || (product.stock_quantity && product.stock_quantity < quantity)
            raise StandardError, "Produto #{product.name} não está mais disponível na quantidade solicitada."
          end

          @order.order_items.build(
            product: product,
            quantity: quantity,
            unit_price: product.price_amount
          )

          # Atualiza estoque se controlado
          if product.stock_quantity
            product.update!(stock_quantity: product.stock_quantity - quantity)
          end
        end

        if @order.save
          # Remove itens da loja do carrinho
          remove_store_items_from_cart(@store)
          
          # Redirecionar para pagamento
          redirect_to new_order_payment_path(@order), notice: 'Pedido criado! Agora finalize o pagamento.'
        else
          raise StandardError, @order.errors.full_messages.join(', ')
        end
      end
    rescue StandardError => e
      reload_cart_data
      flash.now[:alert] = e.message
      render :new
    end
  end

  def cancel
    if @order.can_be_cancelled?
      @order.update(status: 'cancelled')
      
      # Restaura estoque
      @order.order_items.each do |item|
        product = item.product
        if product.stock_quantity
          product.update!(stock_quantity: product.stock_quantity + item.quantity)
        end
      end
      
      redirect_to @order, notice: 'Pedido cancelado com sucesso!'
    else
      redirect_to @order, alert: 'Este pedido não pode ser cancelado.'
    end
  end

  private

  def set_order
    @order = current_user.orders.find(params[:id])
  end

  def multiple_stores_in_cart?
    stores = []
    current_cart.each do |product_id, _|
      product = Product.find_by(id: product_id)
      stores << product.store if product && !stores.include?(product.store)
    end
    stores.size > 1
  end

  def get_single_store_from_cart
    product_id = current_cart.keys.first
    product = Product.find_by(id: product_id)
    product&.store
  end

  def get_cart_items_for_store(store)
    items = {}
    current_cart.each do |product_id, quantity|
      product = Product.find_by(id: product_id)
      if product && product.store == store
        items[product_id] = quantity
      end
    end
    items
  end

  def remove_store_items_from_cart(store)
    current_cart.each do |product_id, _|
      product = Product.find_by(id: product_id)
      if product && product.store == store
        session[:cart].delete(product_id.to_s)
      end
    end
    session[:cart] = {} if session[:cart].empty?
  end

  def reload_cart_data
    @cart_items = []
    @stores = {}
    
    current_cart.each do |product_id, quantity|
      product = Product.find_by(id: product_id)
      next unless product
      
      @stores[product.store] ||= []
      @stores[product.store] << {
        product: product,
        quantity: quantity,
        total: product.price_amount * quantity
      }
      
      @cart_items << {
        product: product,
        quantity: quantity,
        total: product.price_amount * quantity
      }
    end
    
    @cart_total = @cart_items.sum { |item| item[:total] }
  end
end