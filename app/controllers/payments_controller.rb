class PaymentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_order

  def new
    @payment_intent = create_payment_intent
  end

  def create
    begin
      # Processar pagamento via Stripe
      payment_intent = Stripe::PaymentIntent.retrieve(params[:payment_intent_id])
      
      if payment_intent.status == 'succeeded'
        @order.update!(
          payment_status: 'completed',
          payment_intent_id: payment_intent.id,
          payment_method: 'card',
          payment_processed_at: Time.current,
          status: 'confirmed'
        )
        
        # Enviar email de confirmação
        OrderMailer.order_confirmation(@order).deliver_now
        
        redirect_to @order, notice: 'Pagamento realizado com sucesso! Seu pedido foi confirmado.'
      else
        @order.update!(payment_status: 'failed')
        redirect_to @order, alert: 'Pagamento falhou. Tente novamente.'
      end
    rescue Stripe::StripeError => e
      @order.update!(payment_status: 'failed')
      redirect_to @order, alert: "Erro no pagamento: #{e.message}"
    end
  end

  def webhook
    payload = request.body.read
    sig_header = request.env['HTTP_STRIPE_SIGNATURE']
    endpoint_secret = Rails.application.credentials.stripe[:webhook_secret]

    begin
      event = Stripe::Webhook.construct_event(payload, sig_header, endpoint_secret)
    rescue JSON::ParserError => e
      render json: { error: 'Invalid payload' }, status: 400
      return
    rescue Stripe::SignatureVerificationError => e
      render json: { error: 'Invalid signature' }, status: 400
      return
    end

    case event.type
    when 'payment_intent.succeeded'
      payment_intent = event.data.object
      handle_successful_payment(payment_intent)
    when 'payment_intent.payment_failed'
      payment_intent = event.data.object
      handle_failed_payment(payment_intent)
    end

    render json: { status: 'success' }
  end

  private

  def set_order
    @order = current_user.orders.find(params[:order_id])
  end

  def create_payment_intent
    Stripe::PaymentIntent.create({
      amount: (@order.total_with_delivery * 100).to_i, # Stripe usa centavos
      currency: 'brl',
      metadata: {
        order_id: @order.id,
        user_id: current_user.id
      }
    })
  end

  def handle_successful_payment(payment_intent)
    order = Order.find_by(payment_intent_id: payment_intent.id)
    return unless order

    order.update!(
      payment_status: 'completed',
      status: 'confirmed',
      payment_processed_at: Time.current
    )

    OrderMailer.order_confirmation(order).deliver_now
  end

  def handle_failed_payment(payment_intent)
    order = Order.find_by(payment_intent_id: payment_intent.id)
    return unless order

    order.update!(payment_status: 'failed')
  end
end
