FactoryBot.define do
  factory :monitorship do
    user
    topic
    active { true }

    trait :inactive do
      active { false }
    end
  end
end
