# 6. CreateOrders (NOVO - para pedidos)
class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.references :store, null: false, foreign_key: true
      t.decimal :total_amount, precision: 10, scale: 2
      t.string :status, default: 'pending' # pending, confirmed, shipped, delivered, cancelled
      t.text :notes

      t.timestamps
    end

    add_index :orders, [:user_id, :status]
    add_index :orders, [:store_id, :status]
  end
end