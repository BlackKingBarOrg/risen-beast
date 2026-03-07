FactoryBot.define do
  factory :forum do
    site
    sequence(:name) { |n| "Forum #{n}" }
    state { "public" }

    trait :other do
      sequence(:name) { |n| "Other Forum #{n}" }
    end
  end
end
