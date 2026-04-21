module BillettoEvents
  class FetchAndIngest
    include Command::Executable

    def call
      response = BillettoApiClient.fetch_events
      response.each do |raw|
        next if BillettoEvent.exists?(billetto_id: raw[:id])

        event = BillettoEvent.create!(
          billetto_id: raw[:id].to_s,
          title:       raw[:title],
          description: raw[:description],
          starts_at:   raw[:starts_at],
          image_url:   raw.dig(:cover_image, :url),
        )

        Rails.configuration.event_store.publish(
          BillettoEvents::EventIngested.new(data: {
            billetto_id: event.billetto_id,
            title:       event.title,
            description: event.description,
            starts_at:   event.starts_at.iso8601,
            image_url:   event.image_url.to_s,
          }),
          stream_name: "BillettoEvents$all"
        )
      end
    end
  end
end
