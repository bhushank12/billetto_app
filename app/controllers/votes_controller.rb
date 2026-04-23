class VotesController < ApplicationController
  before_action :require_auth

  def create
    event = BillettoEvent.find(params[:event_id])

    Rails.configuration.command_bus.call(
      BillettoEvents::CastVote.new(
        billetto_event_id: event.billetto_id,
        user_id:           @current_user_id,
        direction:         params[:direction]
      )
    )
    respond_to do |format|
      format.html { redirect_to event_path(event), notice: "Vote cast successfully!" }
      format.json { render json: { message: "Vote cast successfully" }, status: :ok }
    end
  rescue => e
    respond_to do |format|
      format.html { redirect_to event_path(event), alert: "Error: #{e.message}" }
      format.json { render json: { error: e.message }, status: :bad_request }
    end
  end
end