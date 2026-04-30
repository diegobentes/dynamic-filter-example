class RoomsController < ApplicationController
  include Sortable
  include Pageable

  before_action :set_hotel
  before_action :set_room, only: [:edit, :update, :destroy]

  def index
    collection = @hotel.rooms
      .filter_by(filter_params)
      .then { |q| apply_order(q, default_col: "number", default_dir: "asc") }

    @rooms = paginate(collection)
  end

  def new
    @room = @hotel.rooms.new
  end

  def create
    @room = @hotel.rooms.new(room_params)
    if @room.save
      redirect_to hotel_rooms_path(@hotel), notice: "Quarto criado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @room.update(room_params)
      redirect_to hotel_rooms_path(@hotel), notice: "Quarto atualizado com sucesso."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @room.destroy
    redirect_to hotel_rooms_path(@hotel), notice: "Quarto removido."
  end

  private

  def set_hotel
    @hotel = Hotel.find(params[:hotel_id])
  end

  def set_room
    @room = @hotel.rooms.find(params[:id])
  end

  def room_params
    params.require(:room).permit(:number, :room_type, :capacity, :price_per_night, :description)
  end

  def filter_params
    params.permit(
      :number, :room_type,
      capacity: [:gte, :lte],
      price_per_night: [:gte, :lte]
    ).to_h
  end
end
