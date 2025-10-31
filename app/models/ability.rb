class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new # guest user (not logged in)
    
    if user.admin?
      can :manage, :all
    elsif user.store_owner?
      can :manage, Store, user: user
      can :manage, Category do |category|
        category.store.user == user
      end
      can :manage, Product do |product|
        product.store.user == user
      end
      can :manage, Price do |price|
        price.product.store.user == user
      end
      can :read, Order do |order|
        order.store.user == user
      end
    else # customer
      can :read, Store, active: true
      can :read, Category
      can :read, Product, active: true
      can :manage, Order, user: user
      can :create, Order
    end
    
    # Todos podem ver lojas e produtos ativos
    can :read, Store, active: true
    can :read, Product, active: true
    can :read, Category
  end
end
