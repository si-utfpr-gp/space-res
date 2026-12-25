FactoryBot.define do
  factory :usage_term_version do
    usage_term
    title { usage_term&.title }
    content { "<div>Regras de uso do espaço.</div>" }
  end
end
