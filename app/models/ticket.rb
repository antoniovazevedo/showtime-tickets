class Ticket < ApplicationRecord
  belongs_to :event
  has_secure_token :token

  CATEGORY_PREFIXES = { "general" => "G", "invite" => "I" }.freeze
  enum :category, { general: "general", invite: "invite" }, default: :general, validate: true

  attr_readonly :event_id, :token, :category, :reference_number

  normalizes :holder_email, with: ->(email) { email.strip.downcase }

  validates :holder_name, presence: true, length: { maximum: 100 }
  validates :holder_email, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }, length: { maximum: 254 }
  validates :seats, numericality: { only_integer: true, greater_than: 0 }
  validates :reference_number, uniqueness: { scope: :event_id }, numericality: { only_integer: true, in: 1000..9999 }
  validates :price_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :notes, length: { maximum: 1000 }

  validate :email_or_phone_number_required
  validate :respects_event_capacity
  validate :no_tickets_once_event_starts, on: :create

  before_validation :assign_reference_number, on: :create
  before_validation :assign_price, on: :create

  scope :paid, -> { where.not(paid_at: nil) }
  scope :unpaid, -> { where(paid_at: nil) }

  def reference
    "#{CATEGORY_PREFIXES.fetch(category)}-#{reference_number}"
  end

  def paid?
    paid_at.present?
  end

  private
  def email_or_phone_number_required
    errors.add(:base, "Email or phone number required") unless holder_email.present? || holder_phone_number.present?
  end

  def respects_event_capacity
    return unless event && seats
    taken = event.tickets.where.not(id: id).sum(:seats)
    errors.add(:base, "Event capacity reached") if taken + seats > event.capacity
  end

  def no_tickets_once_event_starts
    return unless event
    errors.add(:base, "Event has already started") if event.starts_at <= Time.current
  end

  def assign_reference_number
    return if reference_number.present? || event.nil?

    loop do
      self.reference_number = rand(1000..9999)
      break unless event.tickets.exists?(reference_number: reference_number)
    end
  end

  def assign_price
    return if price_cents_came_from_user? || event.nil? || seats.nil?

    return self.price_cents = 0 if invite?
    self.price_cents = event.price_cents * seats
  end
end
