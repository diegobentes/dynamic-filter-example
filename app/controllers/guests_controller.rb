class GuestsController < ApplicationController
  include Sortable
  include Pageable

  before_action :set_hotel
  before_action :set_reservation
  before_action :set_guest, only: [:edit, :update, :destroy]

  def index
    collection = @reservation.guests
      .filter_by(filter_params)
      .then { |q| apply_order(q, default_col: "name", default_dir: "asc") }

    @guests = paginate(collection)
  end

  def new
    @guest = @reservation.guests.new
  end

  def create
    @guest = @reservation.guests.new(guest_params)
    if @guest.save
      assign_room(params[:room_id])
      redirect_to hotel_reservation_path(@hotel, @reservation), notice: "Hóspede adicionado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @guest.update(guest_params)
      @guest.guest_rooms.destroy_all
      assign_room(params[:room_id])
      redirect_to hotel_reservation_path(@hotel, @reservation), notice: "Hóspede atualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @guest.destroy
    redirect_to hotel_reservation_path(@hotel, @reservation), notice: "Hóspede removido."
  end

  private

  def set_hotel
    @hotel = Hotel.find(params[:hotel_id])
  end

  def set_reservation
    @reservation = @hotel.reservations.find(params[:reservation_id])
  end

  def set_guest
    @guest = @reservation.guests.find(params[:id])
  end

  def guest_params
    params.require(:guest).permit(:name, :email, :phone, :document, :document_type)
  end

  def filter_params
    params.permit(:name, :email, :document_type).to_h
  end

  def assign_room(room_id)
    return unless room_id.present?
    room = @reservation.rooms.find_by(id: room_id)
    @guest.guest_rooms.find_or_create_by(room: room) if room
  end
end
