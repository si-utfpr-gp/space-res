FactoryBot.define do
  factory :scheduled_occupation_occurrence do
    scheduled_occupation
    date { Date.new(2027, 3, 1) }
  end
end
