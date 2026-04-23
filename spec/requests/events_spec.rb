require 'swagger_helper'

RSpec.describe 'Events API', type: :request do
  path '/events' do
    get 'List upcoming events' do
      tags 'Events'
      produces 'application/json'

      response '200', 'events found' do
        before do
          create_list(:billetto_event, 3, starts_at: 2.days.from_now)
          get '/events'
        end

        it 'returns events' do
          expect(response).to have_http_status(:ok)
        end
      end
    end
  end

  path '/events/{id}' do
    get 'Show event' do
      tags 'Events'
      produces 'application/json'

      parameter name: :id, in: :path, type: :string

      response '200', 'event found' do
        let(:'Accept') { 'application/json' }
        let(:event) { create(:billetto_event) }
        let(:id) { event.id }

        run_test! do
          expect(response).to have_http_status(:ok)
        end
      end

      response '404', 'event not found' do
        let(:id) { 'invalid' }

        run_test!
      end
    end
  end
end
