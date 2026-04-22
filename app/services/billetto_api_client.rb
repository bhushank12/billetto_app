class BillettoApiClient
  include HTTParty
  base_uri 'https://billetto.dk'

  def self.fetch_events
    response = get('/api/v3/public/events',
      headers: {
        'Accept'       => 'application/json',
        'Api-Keypair'  => ENV['BILLETTO_API_KEY_SECRET']
      }
    )

    raise "Billetto API error: #{response.code} - #{response.body}" unless response.success?

    response.parsed_response.fetch('data', [])
  rescue HTTParty::Error => e
    Rails.logger.error("Billetto API failure: #{e.message}")
    []
  end
end
