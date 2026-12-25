FactoryBot.define do
  factory :reservation_request do
    space
    requester factory: :user
    usage_term_version
    date { Date.new(2027, 3, 1) }
    first_period { "M1" }
    last_period { "M2" }
    justification { "Aula prática de redes." }

    trait :approved do
      status { :approved }
    end
  end
end
