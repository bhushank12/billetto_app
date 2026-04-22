namespace :billetto do
  task ingest: :environment do
    Rails.configuration.command_bus.call(BillettoEvents::FetchAndIngest.new)
  end
end
