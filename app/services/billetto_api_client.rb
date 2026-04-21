class BillettoApiClient
  include HTTParty
  base_uri 'https://api.billetto.com'

  def self.fetch_events
    response = get('/v4/events',
      headers: { 'Authorization' => "ApiKey #{ENV['BILLETTO_API_KEY']}" }
    )
    raise "Billetto API error: #{response.code}" unless response.success?

    response.parsed_response.fetch('data', [])
  rescue HTTParty::Error => e
    Rails.logger.error("Billetto API failure: #{e.message}")
    []
  end
end
