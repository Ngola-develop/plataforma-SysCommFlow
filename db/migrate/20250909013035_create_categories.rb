# 3. CreateCategories (atualizada)
class CreateCategories < ActiveRecord::Migration[8.0]
  def change
    create_table :categories do |t|
      t.string :name, null: false
      t.text :description
      t.references :store, null: false, foreign_key: true # cada categoria pertence a uma loja

      t.timestamps
    end

    add_index :categories, [:store_id, :name], unique: true
  end
end
