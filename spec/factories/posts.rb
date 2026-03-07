FactoryBot.define do
  factory :post do
    topic
    forum { topic.forum }
    user
    site { topic.site }
    body { "initial post body" }
  end
end
