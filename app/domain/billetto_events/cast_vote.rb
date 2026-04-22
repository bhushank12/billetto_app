module BillettoEvents
  class CastVote
    include Command::Executable

    attribute :billetto_event_id, String
    attribute :user_id, String
    attribute :direction, String

    validates :billetto_event_id, :user_id, :direction, presence: true
    validates :direction, inclusion: { in: %w[up down] }

    def call
      already_voted = Rails.configuration.event_store
        .read.stream("Votes$#{billetto_event_id}")
        .select { |e| e.data[:user_id] == user_id }
        .any?

      return if already_voted

      fact_class = direction == "up" ? EventUpvoted : EventDownvoted
      Rails.configuration.event_store.publish(
        fact_class.new(data: { billetto_event_id: billetto_event_id, user_id: user_id }),
        stream_name: "Votes$#{billetto_event_id}"
      )
    end
  end
end
