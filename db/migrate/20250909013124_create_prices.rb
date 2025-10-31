# 5. CreatePrices (sem alterações, mas melhorada)
class CreatePrices < ActiveRecord::Migration[8.0]
  def change
    create_table :prices do |t|
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.date :start_date, null: false
      t.date :end_date
      t.boolean :active, default: true
      t.references :product, null: false, foreign_key: true

      t.timestamps
    end

    add_index :prices, [:product_id, :active]
    add_index :prices, :start_date
  end
end