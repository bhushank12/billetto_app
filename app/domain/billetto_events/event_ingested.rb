module BillettoEvents
  class EventIngested < RailsEventStore::Event
    SCHEMA = {
      billetto_event_id: String,
      title: String,
      description: String,
      starts_at: String,
      image_url: String,
    }.freeze
  end
end
