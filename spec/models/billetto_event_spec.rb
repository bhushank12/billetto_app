require 'rails_helper'

RSpec.describe BillettoEvent, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:billetto_id) }
    it { should validate_uniqueness_of(:billetto_id) }
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:starts_at) }
  end

  describe '.upcoming' do
    it 'returns only future events ordered by starts_at' do
      past = create(:billetto_event, starts_at: 1.day.ago)
      future1 = create(:billetto_event, starts_at: 2.days.from_now)
      future2 = create(:billetto_event, starts_at: 1.day.from_now)

      result = described_class.upcoming

      expect(result).to eq([future2, future1])
      expect(result).not_to include(past)
    end
  end
end
