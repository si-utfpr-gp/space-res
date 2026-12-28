FactoryBot.define do
  factory :space do
    # A space with a department sits in the campus of that department.
    department { nil }
    campus { department&.campus || association(:campus) }
    sequence(:name) { |n| "Sala #{n}" }
    description { Faker::Lorem.sentence }

    trait :with_building do
      building { association :building, campus: campus }
    end

    # With everything the registration asks for; without it, a space as registered before those rules.
    trait :complete do
      with_building
      category { :classroom }
      usage_term
    end

    trait :subspace do
      parent { association :space, :with_building }
      campus { parent.campus }
    end

    trait :requiring_approval do
      requires_approval { true }
    end

    trait :unavailable do
      status { :unavailable }
      unavailability_reason { "Sala em reforma" }
    end

    trait :deactivated do
      status { :deactivated }
    end
  end
end
