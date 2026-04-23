require 'swagger_helper'

RSpec.describe 'Votes API', type: :request do

  let!(:event)   { create(:billetto_event) }
  let(:user_id)  { 'user_clerk_123' }

  # Correct auth stub — stubs the method that actually sets @current_user_id
  def stub_auth(uid)
    allow_any_instance_of(ApplicationController)
      .to receive(:clerk_user_id)
      .and_return(uid)
  end

  path '/events/{event_id}/votes' do
    post 'Cast a vote on an event' do
      tags        'Votes'
      operationId 'castVote'
      consumes    'application/json'
      produces    'application/json'
      security    [{ clerk_session: [] }]

      parameter name: :event_id, in: :path, type: :integer, required: true,
                description: 'Database ID of the event'

      parameter name: :vote, in: :body, schema: {
        type: :object,
        properties: {
          direction: { type: :string, enum: %w[up down] }
        },
        required: ['direction']
      }

      # 200 — successful JSON vote
      response '200', 'vote cast successfully' do
        let(:event_id) { event.id }
        let(:vote)     { { direction: 'up' } }

        before do
          stub_auth(user_id)
        end

        run_test! do
          expect(response).to have_http_status(:ok)
          json = JSON.parse(response.body)
          expect(json['message']).to eq('Vote cast successfully')
        end
      end

      # 400 — invalid direction triggers command bus error
      response '422', 'invalid direction' do
        let(:event_id) { event.id }
        let(:vote)     { { direction: 'sideways' } }

        before do
          stub_auth(user_id)
        end

        run_test! do
          expect(response).to have_http_status(:unprocessable_entity)
          json = JSON.parse(response.body)
          expect(json['error']).to be_present
        end
      end

      # 302 — unauthenticated HTML redirect (documents the auth guard)
      response '302', 'redirects to root when not authenticated' do
        let(:event_id) { event.id }
        let(:vote)     { { direction: 'up' } }

        before { stub_auth(nil) }

        run_test! do
          expect(response).to redirect_to(root_path)
        end
      end
    end
  end

  describe 'POST /events/:event_id/votes' do
    context 'when not authenticated' do
      before { stub_auth(nil) }

      it 'redirects to root_path for HTML requests' do
        post event_votes_path(event), params: { direction: 'up' }
        expect(response).to redirect_to(root_path)
      end

      it 'shows the login alert after following the redirect' do
        post event_votes_path(event), params: { direction: 'up' }
        follow_redirect!
        expect(response.body).to include('Please log in to vote.')
      end

      it 'does not publish any event to the store' do
        expect {
          post event_votes_path(event), params: { direction: 'up' }
        }.not_to change {
          Rails.configuration.event_store
            .read.stream("Votes$#{event.billetto_id}").to_a.size
        }
      end
    end

    context 'when authenticated and casting an upvote (HTML)' do
      before { stub_auth(user_id) }

      it 'redirects to the event page' do
        post event_votes_path(event), params: { direction: 'up' }
        expect(response).to redirect_to(event_path(event))
      end

      it 'shows the success notice after redirect' do
        post event_votes_path(event), params: { direction: 'up' }
        follow_redirect!
        expect(response.body).to include('Vote cast successfully!')
      end

      it 'publishes an EventUpvoted fact to the store' do
        post event_votes_path(event), params: { direction: 'up' }

        facts = Rails.configuration.event_store
                  .read.stream("Votes$#{event.billetto_id}").to_a
        expect(facts.last).to be_a(BillettoEvents::EventUpvoted)
        expect(facts.last.data[:user_id]).to eq(user_id)
      end
    end

    context 'when authenticated and casting an upvote (JSON)' do
      before { stub_auth(user_id) }

      it 'returns 200 with success message' do
        post event_votes_path(event),
          params:  { direction: 'up' }.to_json,
          headers: { 'Content-Type' => 'application/json', 'Accept' => 'application/json' }

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['message']).to eq('Vote cast successfully')
      end
    end

    context 'when authenticated and casting a downvote' do
      before { stub_auth(user_id) }

      it 'redirects to the event page' do
        post event_votes_path(event), params: { direction: 'down' }
        expect(response).to redirect_to(event_path(event))
      end

      it 'publishes an EventDownvoted fact' do
        post event_votes_path(event), params: { direction: 'down' }

        facts = Rails.configuration.event_store
                  .read.stream("Votes$#{event.billetto_id}").to_a
        expect(facts.last).to be_a(BillettoEvents::EventDownvoted)
      end
    end

    context 'when the same user tries to vote twice' do
      before do
        stub_auth(user_id)
        post event_votes_path(event), params: { direction: 'up' }
      end

      it 'still redirects successfully (no crash)' do
        post event_votes_path(event), params: { direction: 'up' }
        expect(response).to redirect_to(event_path(event))
      end

      it 'does not publish a second event' do
        expect {
          post event_votes_path(event), params: { direction: 'up' }
        }.not_to change {
          Rails.configuration.event_store
            .read.stream("Votes$#{event.billetto_id}").to_a.size
        }
      end
    end

    context 'when an invalid direction is sent (HTML)' do
      before { stub_auth(user_id) }

      it 'redirects back to the event' do
        post event_votes_path(event), params: { direction: 'sideways' }
        expect(response).to redirect_to(event_path(event))
      end

      it 'shows an error alert after redirect' do
        post event_votes_path(event), params: { direction: 'sideways' }
        follow_redirect!
        expect(response.body).to include('Error:')
      end
    end

    context 'when an invalid direction is sent (JSON)' do
      before { stub_auth(user_id) }

      it 'returns 400 with an error message' do
        post event_votes_path(event),
          params:  { direction: 'sideways' }.to_json,
          headers: { 'Content-Type' => 'application/json', 'Accept' => 'application/json' }

        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)['error']).to be_present
      end
    end
  end
end
