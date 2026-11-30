class Admin::EventsController < Admin::BaseController
  before_action :set_event, only: %i[show edit update]

  def index = @events = Event.order(:starts_at)
  def show; end
  def edit; end
  def new = @event = Event.new

  def create
    @event = Event.new(event_params)
    if @event.save
      redirect_to [ :admin, @event ], notice: "Event created."
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @event.update(event_params)
      redirect_to [ :admin, @event ], notice: "Event updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  private
    def set_event = @event = Event.find(params[:id])
    def event_params = params.expect(event: [ :name, :location, :starts_at, :ends_at, :description, :capacity, :price ])
end
