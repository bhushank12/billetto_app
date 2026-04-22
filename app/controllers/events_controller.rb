class EventsController < ApplicationController
  def index
    @events = BillettoEvent.upcoming
  end

  def show
    @event = BillettoEvent.find(params[:id])
  end
end
