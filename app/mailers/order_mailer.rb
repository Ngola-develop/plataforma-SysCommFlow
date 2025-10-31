class OrderMailer < ApplicationMailer
  def order_confirmation(order)
    @order = order
    @user = order.user
    @store = order.store
    
    mail(
      to: @user.email,
      subject: "Confirmação do Pedido ##{@order.id} - #{@store.name}"
    )
  end

  def order_status_update(order)
    @order = order
    @user = order.user
    @store = order.store
    
    mail(
      to: @user.email,
      subject: "Atualização do Pedido ##{@order.id} - #{@store.name}"
    )
  end

  def order_shipped(order)
    @order = order
    @user = order.user
    @store = order.store
    
    mail(
      to: @user.email,
      subject: "Seu pedido foi enviado! ##{@order.id} - #{@store.name}"
    )
  end
end
