module BillettoEvents
  class CastVote
    include Command::Executable

    attribute :billetto_event_id, :string
    attribute :user_id, :string
    attribute :direction, :string

    validates :billetto_event_id, :user_id, :direction, presence: true
    validates :direction, inclusion: { in: %w[up down] }

    def call
      already_voted = Rails.configuration.event_store
        .read.stream("Votes$#{billetto_event_id}")
        .to_a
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
