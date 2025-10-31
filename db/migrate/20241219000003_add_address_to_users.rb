class AddAddressToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :address, :text
    add_column :users, :city, :string
    add_column :users, :state, :string
    add_column :users, :zipcode, :string
    add_column :users, :phone, :string
  end
end
