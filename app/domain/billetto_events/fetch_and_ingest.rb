module BillettoEvents
  class FetchAndIngest
    include Command::Executable

    def call
      puts "Starting Billetto event ingestion..."
      response = BillettoApiClient.fetch_events
      puts "Fetched #{response.size} events from API"

      ingested = 0
      skipped  = 0
      response.each do |raw|
        raw = raw.with_indifferent_access
        if BillettoEvent.exists?(billetto_id: raw[:id].to_s)
          puts "Skipping already ingested event: #{raw[:title]}"
          skipped += 1
          next
        end

        if raw[:startdate].blank? || raw[:title].blank?
          puts "Skipping event with missing data: #{raw[:id]} - #{raw[:title]}"
          skipped += 1
          next
        end

        event = BillettoEvent.create!(
          billetto_id: raw[:id].to_s,
          title:       raw[:title],
          description: raw[:description],
          starts_at:   raw[:startdate],
          image_url:   raw[:image_link],
        )

        Rails.configuration.event_store.publish(
          BillettoEvents::EventIngested.new(data: {
            billetto_event_id: event.billetto_id,
            title:       event.title,
            description: event.description,
            starts_at:   event.starts_at.iso8601,
            image_url:   event.image_url.to_s,
          }),
          stream_name: "BillettoEvents$all"
        )

        puts "Ingested: #{event.title}"
        ingested += 1
      end

      puts ""
      puts "Done! Ingested: #{ingested}, Skipped: #{skipped}"
    end
  end
end
