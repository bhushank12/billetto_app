FactoryBot.define do
  factory :vote_count, class: 'ReadModels::VoteCount::Record' do
    billetto_event_id { Faker::Number.unique.number(digits: 5).to_s }
    upvotes { 0 }
    downvotes { 0 }
  end
end
