class AddDeliveryFieldsToOrders < ActiveRecord::Migration[8.0]
  def change
    add_column :orders, :delivery_address, :text
    add_column :orders, :delivery_city, :string
    add_column :orders, :delivery_state, :string
    add_column :orders, :delivery_zipcode, :string
    add_column :orders, :delivery_phone, :string
    add_column :orders, :delivery_fee, :decimal, precision: 10, scale: 2, default: 0
    add_column :orders, :estimated_delivery_date, :date
  end
end
