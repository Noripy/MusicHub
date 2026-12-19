class EventsController < ApplicationController
  def index
    @events = Current.user.events.order(held_on: :desc, created_at: :desc)
  end

  def show
    @event = Current.user.events.find(params[:id])
    # to_a で一度だけ読み込み、ビューの件数表示（size）・有無判定（any?）・一覧で使い回す。
    @track_entries = @event.track_entries.order(created_at: :asc).to_a
  end

  def new
    @event = Current.user.events.build
  end

  def create
    @event = Current.user.events.build(event_params)
    if @event.save
      redirect_to events_path, notice: "イベントを登録しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    @event = Current.user.events.find(params[:id])
  end

  def update
    @event = Current.user.events.find(params[:id])
    if @event.update(event_params)
      redirect_to event_path(@event), notice: "イベントを更新しました"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @event = Current.user.events.find(params[:id])
    @event.destroy
    redirect_to events_path, notice: "イベントを削除しました"
  end

  private

    def event_params
      params.require(:event).permit(:name, :held_on, :venue, :dj_name)
    end
end
