class VotesController < ApplicationController
  #before_action :require_auth

  def create
    # To do setup clerk
    @current_user_id = session[:user_id] || params[:event_id].to_i + 1
    event = BillettoEvent.find(params[:event_id])

    Rails.configuration.command_bus.call(
      BillettoEvents::CastVote.new(
        billetto_event_id: event.billetto_id,
        user_id:           @current_user_id,
        direction:         params[:direction]
      )
    )
    redirect_to event_path(params[:event_id]), notice: "Vote cast successfully!"
  rescue => e
    redirect_to event_path(params[:event_id]), alert: "Error: #{e.message}"
  end
end
