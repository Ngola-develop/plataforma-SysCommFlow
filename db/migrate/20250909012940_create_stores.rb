# 2. CreateStores (NOVO MODEL)
class CreateStores < ActiveRecord::Migration[8.0]
  def change
    create_table :stores do |t|
      t.string :name, null: false
      t.text :description
      t.string :slug, null: false
      t.string :logo_url
      t.string :banner_url
      t.text :address
      t.string :phone
      t.string :email
      t.boolean :active, default: true
      t.references :user, null: false, foreign_key: true # dono da loja

      t.timestamps
    end

    add_index :stores, :slug, unique: true
    add_index :stores, :active
  end
end