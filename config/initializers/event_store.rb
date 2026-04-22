Rails.application.config.after_initialize do
  event_store = RailsEventStore::Client.new

  vote_count_handler = ReadModels::VoteCount.new

  event_store.subscribe(vote_count_handler, to: [
    BillettoEvents::EventUpvoted,
    BillettoEvents::EventDownvoted
  ])

  Rails.configuration.event_store = event_store
end
