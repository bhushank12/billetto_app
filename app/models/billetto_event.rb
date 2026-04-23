class BillettoEvent < ApplicationRecord
  validates :billetto_id, presence: true, uniqueness: true
  validates :title, :starts_at, presence: true

  scope :upcoming, -> { where('starts_at > ?', Time.zone.now).order(:starts_at) }

  def voted_by?(user_id)
    return false if user_id.blank?

    Rails.configuration.event_store
      .read
      .stream("Votes$#{billetto_id}")
      .to_a
      .any? { |e| e.data[:user_id] == user_id }
  end

  def as_api_json(vote_count)
    { id: id, title: title, starts_at: starts_at,
      upvotes: vote_count.upvotes.to_i,
      downvotes: vote_count.downvotes.to_i }
  end
end
