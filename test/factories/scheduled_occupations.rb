FactoryBot.define do
  factory :scheduled_occupation do
    space
    starts_on { Date.new(2027, 3, 1) }
    ends_on { Date.new(2027, 7, 2) }
    weekday { 1 }
    first_period { "M1" }
    last_period { "M2" }
  end
end
