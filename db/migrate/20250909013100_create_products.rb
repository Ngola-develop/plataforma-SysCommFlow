# 4. CreateProducts (CORRIGIDA - removida referência circular)
class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.string :name, null: false
      t.text :description
      t.integer :stock_quantity, default: 0
      t.string :image_url
      t.boolean :active, default: true
      t.references :category, null: false, foreign_key: true
      t.references :store, null: false, foreign_key: true # cada produto pertence a uma loja

      t.timestamps
    end

    add_index :products, :active
    add_index :products, [:store_id, :active]
  end
end
