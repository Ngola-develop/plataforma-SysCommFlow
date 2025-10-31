# app/controllers/store_owner/products_controller.rb
class StoreOwner::ProductsController < StoreOwner::ApplicationController
  before_action :set_store
  before_action :set_product, only: [:show, :edit, :update, :destroy]

  def index
    @products = @store.products.includes(:category, :prices)
  end

  def show
  end

  def new
    @product = @store.products.build
    @categories = @store.categories
  end

  def create
    @product = @store.products.build(product_params)
    
    if @product.save
      redirect_to store_owner_store_product_path(@store, @product), notice: 'Produto criado com sucesso!'
    else
      @categories = @store.categories
      render :new
    end
  end

  def edit
    @categories = @store.categories
  end

  def update
    if @product.update(product_params)
      redirect_to store_owner_store_product_path(@store, @product), notice: 'Produto atualizado com sucesso!'
    else
      @categories = @store.categories
      render :edit
    end
  end

  def destroy
    @product.destroy
    redirect_to store_owner_store_products_path(@store), notice: 'Produto removido com sucesso!'
  end

  private

  def set_store
    @store = current_user.stores.find(params[:store_id])
  end

  def set_product
    @product = @store.products.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :description, :stock_quantity, :image_url, :category_id, :active)
  end
end