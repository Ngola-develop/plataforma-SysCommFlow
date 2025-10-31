# app/controllers/home_controller.rb
class HomeController < ApplicationController
  def index
    @featured_stores = Store.active.recent.limit(8)
    @recent_products = Product.active.includes(:store, :category).recent.limit(12)
    @total_stores = Store.active.count
    @total_products = Product.active.count
  end
end