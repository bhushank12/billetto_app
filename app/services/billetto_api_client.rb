class BillettoApiClient
  include HTTParty
  base_uri 'https://api.billetto.com'

  def self.fetch_events
    response = get('/v4/events',
      headers: { 'Authorization' => "ApiKey #{ENV['BILLETTO_API_KEY']}" },
      query: { per_page: 100 }
    )
    raise "Billetto API error: #{response.code}" unless response.success?

    response.parsed_response.fetch('data', []).map { |e| e.deep_symbolize_keys }
  rescue HTTParty::Error => e
    Rails.logger.error("Billetto API failure: #{e.message}")
    []
  end
end
