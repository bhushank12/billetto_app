require 'rails_helper'

RSpec.describe BillettoEvent, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:billetto_id) }
    it { should validate_uniqueness_of(:billetto_id) }
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:starts_at) }
  end

  describe '.upcoming' do
    let!(:future_event) { create(:billetto_event, starts_at: 2.days.from_now) }
    let!(:past_event)   { create(:billetto_event, starts_at: 2.days.ago) }

    it 'returns only future events' do
      expect(BillettoEvent.upcoming).to include(future_event)
      expect(BillettoEvent.upcoming).not_to include(past_event)
    end

    it 'orders by starts_at ascending' do
      near  = create(:billetto_event, starts_at: 1.day.from_now)
      far   = create(:billetto_event, starts_at: 10.days.from_now)
      expect(BillettoEvent.upcoming.first).to eq(near)
    end
  end
end
