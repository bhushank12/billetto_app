module ReadModels
  class VoteCount
    include Handler.async(queue: "default")

    subscribes_to BillettoEvents::EventUpvoted,
                  BillettoEvents::EventDownvoted

    class Record < ApplicationRecord
      self.table_name = "vote_counts"
    end

    def call(fact)
      event_id = fact.data.fetch(:event_id)
      column   = fact.is_a?(BillettoEvents::EventUpvoted) ? :upvotes : :downvotes

      ApplicationRecord.transaction do
        record = Record.find_or_initialize_by(billetto_event_id: event_id)
        record.lock! if record.persisted?
        record[column] = (record[column] || 0) + 1
        record.save!
      end
    end
  end
end
