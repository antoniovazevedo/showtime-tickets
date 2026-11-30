require 'rails_helper'

RSpec.describe Ticket, type: :model do
  it "has a valid factory" do
    expect(build(:ticket)).to be_valid
  end

  it "gets a token" do
    ticket = build(:ticket)
    expect(ticket.token).to be_present
  end

  it "does not allow change of token" do
    ticket = create(:ticket)
    expect {
      ticket.token = "new-token"
    }.to raise_error(ActiveRecord::ReadonlyAttributeError)
  end

  it "does not allow change of event" do
    ticket = create(:ticket)
    other_event = create(:event)
    expect {
      ticket.event = other_event
     }.to raise_error(ActiveRecord::ReadonlyAttributeError)
  end

  it "requires holder_name" do
    ticket = build(:ticket, holder_name: nil)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:holder_name, :blank)
  end

  it "requires holder_name to be at most 100 characters" do
    ticket = build(:ticket, holder_name: "a" * 101)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:holder_name, :too_long)

    ticket = build(:ticket, holder_name: "a" * 100)
    expect(ticket).to be_valid
  end

  it "requires a valid email address" do
    ticket = build(:ticket, holder_email: "invalid-email")
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:holder_email, :invalid)

    ticket = build(:ticket, holder_email: "guest@example.com")
    expect(ticket).to be_valid
  end

  it "requires holder_email to be at most 254 characters" do
    ticket = build(:ticket, holder_email: "a" * 243 + "@example.com")
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:holder_email, :too_long)
  end

  it "normalizes email address" do
    ticket = build(:ticket, holder_email: "GUEST@EXAMPLE.COM")
    expect(ticket.holder_email).to eq("guest@example.com")

    ticket = build(:ticket, holder_email: " guest@example.com ")
    expect(ticket.holder_email).to eq("guest@example.com")
  end

  it "requires email or phone number" do
    ticket = build(:ticket, holder_email: nil, holder_phone_number: nil)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:base, "Email or phone number required")

    ticket = build(:ticket, holder_email: "guest@example.com", holder_phone_number: nil)
    expect(ticket).to be_valid

    ticket = build(:ticket, holder_email: nil, holder_phone_number: "912345678")
    expect(ticket).to be_valid
  end

  it "requires a valid seats number" do
    ticket = build(:ticket, seats: nil)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:seats, :not_a_number)

    ticket = build(:ticket, seats: 0)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:seats, :greater_than)

    ticket = build(:ticket, seats: 0.5)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:seats, :not_an_integer)

    ticket = build(:ticket, seats: 1)
    expect(ticket).to be_valid
  end

  it "is invalid when the event is full" do
    event = create(:event, capacity: 1)
    create(:ticket, event:)

    ticket = build(:ticket, event:)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:base, "Event capacity reached")
  end

  it "is invalid once the event starts" do
    time = Time.zone.local(2026, 1, 1, 21, 0)
    event = create(:event, starts_at: time)

    travel_to(time - 1.second)
    ticket = build(:ticket, event:)
    expect(ticket).to be_valid

    travel_to(time)
    ticket = build(:ticket, event:)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:base, "Event has already started")

    travel_to(time + 1.second)
    ticket = build(:ticket, event:)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:base, "Event has already started")
  end

  it "keeps existing ticket valid after the event starts" do
    time = Time.zone.local(2026, 1, 1, 21, 0)
    event = create(:event, starts_at: time)

    travel_to(time - 1.second)
    ticket = create(:ticket, event:)

    travel_to(time + 1.second)
    expect(ticket.update(checked_in_at: Time.current)).to be true

    ticket.reload
    expect(ticket.checked_in_at).to be_within(1.second).of(Time.current)
  end

  it "respects capacity with multiple seat tickets" do
    event = create(:event, capacity: 5)
    create(:ticket, event:, seats: 3)

    ticket = build(:ticket, event:, seats: 3)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:base, "Event capacity reached")

    ticket = build(:ticket, event:, seats: 2)
    expect(ticket).to be_valid
  end

  it "respects capacity when updating seats" do
    event = create(:event, capacity: 5)
    ticket = create(:ticket, event:, seats: 3)

    expect(ticket.update(seats: 5)).to be true
    expect(ticket.update(seats: 6)).to be false
    expect(ticket.errors).to be_of_kind(:base, "Event capacity reached")
  end

  it "has a default category of 'general'" do
    ticket = build(:ticket)
    expect(ticket.category).to eq("general")
  end

  it "requires category to be one of the allowed values" do
    ticket = build(:ticket, category: 'invalid')
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:category, :inclusion)

    ticket = build(:ticket, category: 'general')
    expect(ticket).to be_valid

    ticket = build(:ticket, category: :invite)
    expect(ticket).to be_valid
  end

  it "does not allow change of category" do
    ticket = create(:ticket, category: "general")
    expect {
        ticket.category = "invite"
      }.to raise_error(ActiveRecord::ReadonlyAttributeError)
  end

  it "gets a reference number" do
    event = create(:event)
    ticket = create(:ticket, event:)

    expect(ticket.reference_number).to be_between(1000, 9999)
  end

  it "can reuse reference numbers across events" do
    event1 = create(:event)
    ticket1 = create(:ticket, event: event1)

    event2 = create(:event)
    ticket2 = build(:ticket, event: event2, reference_number: ticket1.reference_number)

    expect(ticket2.save).to be(true)
  end

  it "retries when reference number is taken" do
    event = create(:event)
    create(:ticket, event:, reference_number: 1234)
    ticket = build(:ticket, event:)

    allow(ticket).to receive(:rand).and_return(1234, 5678)

    ticket.save!
    expect(ticket.reference_number).to eq(5678)
  end

  it "does not allow change of reference number" do
    ticket = create(:ticket, reference_number: 1234)
    expect {
      ticket.reference_number = 9999
    }.to raise_error(ActiveRecord::ReadonlyAttributeError)
  end

  it "does not allow a duplicate reference number in the same event" do
    event = create(:event)
    create(:ticket, event:, reference_number: 1234)

    ticket = build(:ticket, event:, reference_number: 1234)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:reference_number, :taken)
  end

  it "requires a reference number in a valid range" do
    ticket = build(:ticket, reference_number: 999)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:reference_number, :in)

    ticket = build(:ticket, reference_number: 10000)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:reference_number, :in)

    ticket = build(:ticket, reference_number: 1234)
    expect(ticket).to be_valid
  end

  it "returns a formatted reference" do
    ticket = build(:ticket, category: :general, reference_number: 1234)
    expect(ticket.reference).to eq("G-1234")

    ticket = build(:ticket, category: :invite, reference_number: 5678)
    expect(ticket.reference).to eq("I-5678")
  end

  it "requires price_cents to be a non-negative integer" do
    ticket = build(:ticket, price_cents: "a")
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:price_cents, :not_a_number)

    ticket = build(:ticket, price_cents: -1)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:price_cents, :greater_than_or_equal_to)

    ticket = build(:ticket, price_cents: 0.5)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:price_cents, :not_an_integer)

    ticket = build(:ticket, price_cents: 1)
    expect(ticket).to be_valid
  end

  it "uses event price and seats to set ticket price" do
    event = create(:event, price_cents: 100)

    ticket = create(:ticket, event:, seats: 1)
    expect(ticket.price_cents).to eq(100)

    ticket = create(:ticket, event:, seats: 2)
    expect(ticket.price_cents).to eq(200)
  end

  it "keeps explicit price" do
    event = create(:event, price_cents: 100)
    ticket = create(:ticket, event:, price_cents: 200)
    expect(ticket.price_cents).to eq(200)

    ticket = create(:ticket, event:, price_cents: 0)
    expect(ticket.price_cents).to eq(0)
  end

  it "has no price for an invite" do
    event = create(:event, price_cents: 100)
    ticket = create(:ticket, event:, category: :invite)
    expect(ticket.price_cents).to eq(0)
  end

  it "keeps explicit price for an invite" do
    event = create(:event, price_cents: 100)
    ticket = create(:ticket, event:, category: :invite, price_cents: 200)
    expect(ticket.price_cents).to eq(200)
  end

  it "keeps price when event price changes" do
    event = create(:event, price_cents: 100)
    ticket = create(:ticket, event:, seats: 1)
    expect(ticket.price_cents).to eq(100)

    event.update!(price_cents: 200)

    expect(ticket.reload.price_cents).to eq(100)
  end

  it "scopes paid and unpaid tickets" do
    unpaid = create(:ticket, paid_at: nil)
    paid = create(:ticket, paid_at: 1.day.ago)

    expect(Ticket.paid).to contain_exactly(paid)
    expect(Ticket.unpaid).to contain_exactly(unpaid)
  end

  it "is paid only when paid_at is set" do
    ticket = build(:ticket, paid_at: nil)
    expect(ticket.paid?).to be(false)

    ticket.paid_at = Time.current
    expect(ticket.paid?).to be(true)
  end

  it "requires notes to be at most 1000 characters" do
    ticket = build(:ticket, notes: "a" * 1000)
    expect(ticket).to be_valid

    ticket = build(:ticket, notes: "a" * 1001)
    expect(ticket).not_to be_valid
    expect(ticket.errors).to be_of_kind(:notes, :too_long)
  end
end
