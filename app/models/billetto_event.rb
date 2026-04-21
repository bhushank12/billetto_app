class BillettoEvent < ApplicationRecord
  validates :billetto_id, presence: true, uniqueness: true
  validates :title, :starts_at, presence: true
end
