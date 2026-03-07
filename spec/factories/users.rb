FactoryBot.define do
  factory :user do
    site
    sequence(:login) { |n| "user#{n}" }
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "test1234" }
    password_confirmation { "test1234" }
    state { "active" }
    activated_at { 4.days.ago }
    activation_code { "8f24789ae988411ccf33ab0c30fe9106fab32e9b" }
    remember_token { "foo-bar" }
    remember_token_expires_at { 5.days.from_now }
    posts_count { 0 }

    trait :admin do
      admin { true }
    end

    trait :pending do
      state { "pending" }
      activated_at { nil }
    end

    trait :suspended do
      state { "suspended" }
    end

    trait :passive do
      state { "passive" }
      activated_at { nil }
      activation_code { nil }
    end
  end
end
