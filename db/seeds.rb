return unless Rails.env.development?

Event.find_or_create_by!(name: "Spring Show") do |event|
  event.location = "Teatro Municipal"
  event.starts_at = 2.weeks.from_now.change(hour: 21)
  event.ends_at = 2.weeks.from_now.change(hour: 23)
  event.capacity = 80
  event.price = "12.50"
end

Event.find_or_create_by!(name: "Summer Gala") do |event|
  event.location = "Jardim da Estrela"
  event.starts_at = 2.months.from_now.change(hour: 20)
  event.ends_at = 2.months.from_now.change(hour: 23, min: 30)
  event.capacity = 150
  event.price = "20"
end
