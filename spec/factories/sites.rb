FactoryBot.define do
  factory :site do
    name { "Default" }
    host { "" }

    trait :other do
      name { "Other" }
      sequence(:host) { |n| "other#{n}.test.host" }
    end
  end
end
