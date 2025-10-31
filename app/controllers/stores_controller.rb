# app/controllers/stores_controller.rb
class StoresController < ApplicationController
  before_action :set_store, only: [:show, :products, :contact]

  def index
    @stores = Store.active.includes(:user, :products, :categories)
    @stores = @stores.where('name ILIKE ?', "%#{params[:search]}%") if params[:search].present?
    @stores = @stores.page(params[:page]) if defined?(Kaminari)
  end

  def show
    @categories = @store.categories.includes(:products)
    @featured_products = @store.products.active.recent.limit(8)
    @total_products = @store.products.active.count
  end

  def products
    @products = @store.products.active.includes(:category, :prices)
    
    # Filtro por categoria
    if params[:category_id].present?
      @products = @products.joins(:category).where(categories: { id: params[:category_id] })
    end
    
    # Filtro por busca
    if params[:search].present?
      @products = @products.where('name ILIKE ? OR description ILIKE ?', 
                                 "%#{params[:search]}%", "%#{params[:search]}%")
    end
    
    # Ordenação
    @products = @products.order(:name)
    
    # Para o select de categorias no filtro
    @categories = @store.categories.order(:name)
    
    # Paginação (se estiver usando kaminari)
    # @products = @products.page(params[:page]).per(12)
  end

  def contact
    # Apenas renderiza a view de contato da loja
  end

  private

  def set_store
    @store = Store.friendly.find(params[:slug] || params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to stores_path, alert: 'Loja não encontrada.'
  end
end