module BillettoEvents
  class CastVote
    include Command::Executable

    attribute :event_id, String
    attribute :user_id, String
    attribute :direction, String

    validates :event_id, :user_id, :direction, presence: true
    validates :direction, inclusion: { in: %w[up down] }

    def call
      already_voted = Rails.configuration.event_store
        .read.stream("Votes$#{event_id}")
        .select { |e| e.data[:user_id] == user_id }
        .any?

      return if already_voted

      fact_class = direction == "up" ? EventUpvoted : EventDownvoted
      Rails.configuration.event_store.publish(
        fact_class.new(data: { event_id: event_id, user_id: user_id }),
        stream_name: "Votes$#{event_id}"
      )
    end
  end
end
