class EventsController < ApplicationController
  def index
    @events = BillettoEvent.upcoming
    @vote_counts = ReadModels::VoteCount::Record
      .where(billetto_event_id: @events.pluck(:billetto_id))
      .index_by(&:billetto_event_id)
  end

  def show
    @event = BillettoEvent.find(params[:id])
    @vote_count = ReadModels::VoteCount::Record
      .find_or_initialize_by(billetto_event_id: @event.billetto_id)
    if @current_user_id
      @already_voted = Rails.configuration.event_store
        .read
        .stream("Votes$#{@event.billetto_id}")
        .to_a
        .any? { |e| e.data[:user_id] == @current_user_id }
    end

    respond_to do |format|
      format.html
      format.json do
        render json: { id: @event.id, title: @event.title, starts_at: @event.starts_at,
          upvotes: @vote_count.upvotes.to_i, downvotes: @vote_count.downvotes.to_i
        }
      end
    end
  end
end
