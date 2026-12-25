FactoryBot.define do
  factory :audit_log do
    user
    action { "space_created" }
    auditable factory: :space
    auditable_label { auditable&.name }
  end
end
