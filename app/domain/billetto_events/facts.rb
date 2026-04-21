module BillettoEvents
  class EventIngested < RailsEventStore::Event
    SCHEMA = {
      billetto_id: String,
      title: String,
      description: String,
      starts_at: String,
      image_url: String,
    }.freeze
  end

  class EventUpvoted < RailsEventStore::Event
    SCHEMA = {
      event_id: String,
      user_id: String,
    }.freeze
  end

  class EventDownvoted < RailsEventStore::Event
    SCHEMA = {
      event_id: String,
      user_id: String,
    }.freeze
  end
end
