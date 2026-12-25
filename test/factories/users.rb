FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email_address { Faker::Internet.unique.email }
    password { "password" }

    trait :admin do
      role { :admin }
    end

    trait :responsible do
      role { :responsible }
    end

    trait :with_department do
      department
    end
  end
end
