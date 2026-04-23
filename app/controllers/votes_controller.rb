class VotesController < ApplicationController
  before_action :require_auth
  before_action :set_event

  def create
    Rails.configuration.command_bus.call(cast_vote_command)

    respond_to do |format|
      format.html { redirect_to event_path(@event), notice: "Vote cast successfully!" }
      format.json { render json: { message: "Vote cast successfully" }, status: :ok }
    end
  rescue ActiveModel::ValidationError => e
    respond_to do |format|
      format.html { redirect_to event_path(@event), alert: "Error: #{e.message}" }
      format.json { render json: { error: e.message }, status: :unprocessable_content }
    end
  end

  private

  def set_event
    @event = BillettoEvent.find(params[:event_id])
  end

  def cast_vote_command
    BillettoEvents::CastVote.new(
      billetto_event_id: @event.billetto_id,
      user_id:           @current_user_id,
      direction:         params[:direction]
    )
  end
end
