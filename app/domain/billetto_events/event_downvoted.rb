module BillettoEvents
  class EventDownvoted < RailsEventStore::Event
    SCHEMA = {
      billetto_event_id: String,
      user_id: String,
    }.freeze
  end
end
