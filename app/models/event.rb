class Event < ApplicationRecord
  has_many :tickets, dependent: :restrict_with_error

  validates :name, :starts_at, :ends_at, :location, presence: true
  validates :name, :location, length: { maximum: 200 }
  validates :ends_at, comparison: { greater_than: :starts_at }, if: :starts_at?
  validates :capacity, numericality: { only_integer: true, greater_than: 0 }
  validates :price_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  validate :capacity_not_below_issued_tickets, if: :capacity_changed?

  def price = price_cents / 100.0
  def price=(euros)
    return if euros.blank?
    self.price_cents = (BigDecimal(euros.to_s, exception: false)&.*(100))&.to_i
  end

  private
  def capacity_not_below_issued_tickets
    return if capacity.nil?
    errors.add(:capacity, "cannot be below booked seats") if capacity < tickets.sum(:seats)
  end
end
