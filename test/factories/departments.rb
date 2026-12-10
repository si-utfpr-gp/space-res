FactoryBot.define do
  factory :department do
    campus
    sequence(:name) { |n| "Departamento #{n}" }
  end
end
