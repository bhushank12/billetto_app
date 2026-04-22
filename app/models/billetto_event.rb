class BillettoEvent < ApplicationRecord
  validates :billetto_id, presence: true, uniqueness: true
  validates :title, :starts_at, presence: true

  scope :upcoming, -> { where('starts_at > ?', Time.zone.now).order(:starts_at) }
end
