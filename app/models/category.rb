class Category < ApplicationRecord
  belongs_to :store
  has_many :products, dependent: :destroy

  validates :name, presence: true
  validates :description, presence: true
  validates :name, uniqueness: { scope: :store_id }

  scope :with_products, -> { joins(:products).distinct }
end
