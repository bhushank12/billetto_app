module BillettoEvents
  def self.subscriptions
    [
      ReadModels::VoteCount.subscriptions,
    ].reduce(&:merge)
  end
end
