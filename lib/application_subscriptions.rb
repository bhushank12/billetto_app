class ApplicationSubscriptions
  def handlers
    BillettoEvents.subscriptions
  end
end
