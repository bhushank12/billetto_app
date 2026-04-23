module ReadModels
  class VoteCount
    include Handler.async(queue: "default")

    class Record < ApplicationRecord
      self.table_name = "vote_counts"

      def self.for_events(events)
        where(billetto_event_id: events.pluck(:billetto_id))
          .index_by(&:billetto_event_id)
      end

      def self.for_event(event)
        find_or_initialize_by(billetto_event_id: event.billetto_id)
      end
    end

    def call(fact)
      billetto_event_id = fact.data.fetch(:billetto_event_id)
      column   = fact.is_a?(::BillettoEvents::EventUpvoted) ? :upvotes : :downvotes

      ApplicationRecord.transaction do
        record = Record.find_or_initialize_by(billetto_event_id: billetto_event_id)
        record.lock! if record.persisted?
        record[column] = (record[column] || 0) + 1
        record.save!
      end
    end
  end
end
