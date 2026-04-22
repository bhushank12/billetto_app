class VotesController < ApplicationController
  before_action :require_auth

  def create
    Rails.configuration.command_bus.call(
      BillettoEvents::CastVote.new(
        event_id:  params[:event_id],
        user_id:   @current_user_id,
        direction: params[:direction]
      )
    )
    redirect_back fallback_location: events_path
  end
end
