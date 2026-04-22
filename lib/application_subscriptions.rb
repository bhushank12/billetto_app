class ApplicationSubscriptions
  def handlers
    {
      BillettoEvents::EventUpvoted   => ReadModels::VoteCount,
      BillettoEvents::EventDownvoted => ReadModels::VoteCount,
    }
  end
end
