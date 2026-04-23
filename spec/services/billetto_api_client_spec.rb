require 'rails_helper'

RSpec.describe BillettoApiClient do
  describe '.fetch_events' do
    let(:mock_response) do
      {
        'data' => [
          { 'id' => '1', 'title' => 'Test Event', 'startdate' => Time.now }
        ]
      }
    end

    it 'returns parsed data on success' do
      allow(described_class).to receive(:get).and_return(
        double(success?: true, parsed_response: mock_response)
      )

      result = described_class.fetch_events
      expect(result).to eq(mock_response['data'])
    end

    it 'raises error when response is not successful' do
      allow(described_class).to receive(:get).and_return(
        double(success?: false, code: 500, body: 'Error')
      )

      expect {
        described_class.fetch_events
      }.to raise_error(RuntimeError)
    end

    it 'returns empty array on HTTParty error' do
      allow(described_class).to receive(:get).and_raise(HTTParty::Error.new('fail'))

      expect(described_class.fetch_events).to eq([])
    end
  end
end