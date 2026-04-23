FactoryBot.define do
  factory :billetto_event do
    billetto_id { Faker::Number.unique.number(digits: 5).to_s }
    title { Faker::Lorem.sentence }
    description { Faker::Lorem.paragraph }
    starts_at { Faker::Time.forward(days: 30) }
    image_url { Faker::Internet.url }
  end
end
