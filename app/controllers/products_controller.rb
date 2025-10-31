# app/controllers/products_controller.rb
class ProductsController < ApplicationController
  before_action :set_store
  before_action :set_product

  def show
    @related_products = @store.products.active
                              .where(category: @product.category)
                              .where.not(id: @product.id)
                              .limit(4)
  end

  private

  def set_store
    @store = Store.friendly.find(params[:store_slug])
  end

  def set_product
    @product = @store.products.find(params[:id])
  end
end