module BillettoEvents
  class EventDownvoted < RailsEventStore::Event
    SCHEMA = {
      event_id: String,
      user_id: String,
    }.freeze
  end
end
