FactoryBot.define do
  factory :space_responsibility do
    user factory: %i[user responsible]
    space
  end
end
