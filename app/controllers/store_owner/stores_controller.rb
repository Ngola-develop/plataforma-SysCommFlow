# app/controllers/store_owner/stores_controller.rb
class StoreOwner::StoresController < StoreOwner::ApplicationController
  before_action :set_store, only: [:show, :edit, :update, :destroy]

  def index
    @stores = current_user.stores
  end

  def show
    @products_count = @store.products.count
    @categories_count = @store.categories.count
    @orders_count = @store.orders.count
  end

  def new
    @store = current_user.stores.build
  end

  def create
    @store = current_user.stores.build(store_params)
    
    if @store.save
      redirect_to store_owner_store_path(@store), notice: 'Loja criada com sucesso!'
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @store.update(store_params)
      redirect_to store_owner_store_path(@store), notice: 'Loja atualizada com sucesso!'
    else
      render :edit
    end
  end

  def destroy
    @store.destroy
    redirect_to store_owner_stores_path, notice: 'Loja removida com sucesso!'
  end

  private

  def set_store
    @store = current_user.stores.find(params[:id])
  end

  def store_params
    params.require(:store).permit(:name, :description, :logo_url, :banner_url, :address, :phone, :email, :active)
  end
end