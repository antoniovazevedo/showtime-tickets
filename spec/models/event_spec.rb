require 'rails_helper'

RSpec.describe Event, type: :model do
  it "has a valid factory" do
    expect(build(:event)).to be_valid
  end

  it "requires name, starts_at, ends_at, location, capacity" do
    event = build(:event, name: nil, starts_at: nil, ends_at: nil, location: nil, capacity: nil)
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:name, :blank)
    expect(event.errors).to be_of_kind(:starts_at, :blank)
    expect(event.errors).to be_of_kind(:ends_at, :blank)
    expect(event.errors).to be_of_kind(:location, :blank)
    expect(event.errors).to be_of_kind(:capacity, :not_a_number)
  end

  it "requires name to be at most 200 characters long" do
    event = build(:event, name: "a" * 201)
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:name, :too_long)

    event = build(:event, name: "a" * 200)
    expect(event).to be_valid
  end

  it "requires location to be at most 200 characters long" do
    event = build(:event, location: "a" * 201)
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:location, :too_long)

    event = build(:event, location: "a" * 200)
    expect(event).to be_valid
  end

  it "requires ends_at to be after starts_at" do
    event = build(:event, ends_at: 1.day.ago)
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:ends_at, :greater_than)

    time = 1.day.from_now
    event = build(:event, starts_at: time, ends_at: time)
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:ends_at, :greater_than)
  end

  it "checks ends_at only if starts_at is present" do
    event = build(:event, starts_at: nil, ends_at: 1.day.from_now)
    expect(event).not_to be_valid
    expect(event.errors[:ends_at]).to be_empty
    expect(event.errors).to be_of_kind(:starts_at, :blank)
  end

  it "requires capacity to be a number" do
    event = build(:event, capacity: "a")
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:capacity, :not_a_number)
  end

  it "requires capacity to not be below booked seats" do
    event = create(:event, capacity: 3)
    create(:ticket, event:, seats: 3)

    event.capacity = 2
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:capacity, "cannot be below booked seats")

    event.capacity = 3
    expect(event).to be_valid
  end

  it "validates capacity only when changed" do
    event = create(:event)
    create(:ticket, event:)
    create(:ticket, event:)
    event.update_column(:capacity, 1)
    expect(event.update(name: "new name")).to be(true)
  end

  it "allows raising of capacity" do
    event = create(:event, capacity: 1)
    create(:ticket, event:)

    expect(event.update(capacity: 2)).to be(true)
  end

  it "requires capacity to be an integer greater than zero" do
    event = build(:event, capacity: 0)
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:capacity, :greater_than)

    event = build(:event, capacity: 1.5)
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:capacity, :not_an_integer)

    event = build(:event, capacity: 1)
    expect(event).to be_valid
  end

  it "cannot be deleted if it has tickets" do
    event = create(:event)
    create(:ticket, event:)
    destroyed = nil

    expect {
      destroyed = event.destroy
    }.not_to change(Event, :count)
    expect(destroyed).to be false
    expect(event.errors).to be_of_kind(:base, :"restrict_dependent_destroy.has_many")
  end

  it "can be deleted if it has no tickets" do
    event = create(:event)
    expect {
      event.destroy
    }.to change(Event, :count).by(-1)
  end

  it "has a default price of 0" do
    event = create(:event)
    expect(event.price_cents).to eq(0)
  end

  it "requires price_cents to be a non-negative integer" do
    event = build(:event, price_cents: "a")
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:price_cents, :not_a_number)

    event = build(:event, price_cents: -1)
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:price_cents, :greater_than_or_equal_to)

    event = build(:event, price_cents: 0.5)
    expect(event).not_to be_valid
    expect(event.errors).to be_of_kind(:price_cents, :not_an_integer)

    event = build(:event, price_cents: 1)
    expect(event).to be_valid
  end

  it "converts price to price_cents" do
    event = build(:event, price: "12.50")
    expect(event.price_cents).to eq(1250)

    event = build(:event, price: "abc")
    expect(event).not_to be_valid
    expect(event.price_cents).to eq(nil)
  end
end
