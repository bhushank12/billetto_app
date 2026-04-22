event_store = RailsEventStore::Client.new

ApplicationSubscriptions.new.handlers.each do |event_class, handler|
  event_store.subscribe(handler, to: [event_class])
end

Rails.configuration.event_store = event_store
