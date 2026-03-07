FactoryBot.define do
  factory :topic do
    forum
    user
    site { forum.site }
    sequence(:title) { |n| "Topic #{n}" }
    body { "Initial body" }
    hits { 0 }
    sticky { 0 }
    last_updated_at { 5.days.ago }

    trait :sticky do
      sticky { 1 }
    end

    trait :locked do
      locked { true }
    end
  end
end
