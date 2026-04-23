class EventsController < ApplicationController
  def index
    @events = BillettoEvent.upcoming
    @vote_counts = ReadModels::VoteCount::Record.for_events(@events)
  end

  def show
    @event = BillettoEvent.find(params[:id])
    @vote_count = ReadModels::VoteCount::Record.for_event(@event)
    @already_voted = @event.voted_by?(@current_user_id)

    respond_to do |format|
      format.html
      format.json { render json: @event.as_api_json(@vote_count) }
    end
  end

  private

  def set_event
    @event = BillettoEvent.find(params[:id])
  end
end
