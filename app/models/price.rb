class Price < ApplicationRecord
  belongs_to :product
  
  validates :amount, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :start_date, presence: true
  
  validate :end_date_after_start_date, if: :end_date?
  validate :no_overlapping_prices
  
  scope :active, -> { where(active: true) }
  scope :current, -> { where('start_date <= ? AND (end_date IS NULL OR end_date >= ?)', Date.current, Date.current) }

  before_validation :set_default_active, on: :create
  
  private

  def set_default_active
    self.active = true if active.nil?
  end
  
  def end_date_after_start_date
    return unless end_date && start_date
    
    if end_date < start_date
      errors.add(:end_date, "deve ser posterior à data de início")
    end
  end

  def no_overlapping_prices
    return unless product_id && start_date

    overlapping = Price.where(product: product, active: true)
                      .where.not(id: id)
                      .where(
                        "(start_date <= ? AND (end_date IS NULL OR end_date >= ?)) OR " \
                        "(start_date <= ? AND (end_date IS NULL OR end_date >= ?))",
                        start_date, start_date,
                        end_date || Date.current + 1000.years, end_date || Date.current + 1000.years
                      )

    if overlapping.exists?
      errors.add(:base, "Existe um preço ativo que se sobrepõe a este período")
    end
  end
end
