require 'rails_helper'

RSpec.describe ReadModels::VoteCount::Record, type: :model do
  describe 'incrementing votes' do
    let!(:event) { create(:billetto_event) }

    it 'starts at zero' do
      record = described_class.find_or_initialize_by(billetto_event_id: event.billetto_id)
      expect(record.upvotes.to_i).to eq(0)
      expect(record.downvotes.to_i).to eq(0)
    end

    it 'persists upvote increment' do
      record = described_class.find_or_create_by!(billetto_event_id: event.billetto_id)
      record.update!(upvotes: 1)
      expect(described_class.find_by(billetto_event_id: event.billetto_id).upvotes).to eq(1)
    end
  end
end
