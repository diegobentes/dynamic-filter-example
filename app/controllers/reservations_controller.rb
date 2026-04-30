class ReservationsController < ApplicationController
  include Sortable
  include Pageable

  before_action :set_hotel
  before_action :set_reservation, only: [:show, :edit, :update, :destroy, :assign_rooms]

  def index
    collection = @hotel.reservations
      .includes(:rooms, :guests)
      .filter_by(filter_params)
      .then { |q| apply_order(q, default_col: "created_at", default_dir: "desc") }

    @reservations = paginate(collection)
  end

  def show
  end

  def new
    @reservation = @hotel.reservations.new(check_in: Date.today, check_out: Date.today + 1)
    @available_rooms = @hotel.rooms.order(:number)
  end

  def create
    @reservation = @hotel.reservations.new(reservation_params)
    if @reservation.save
      assign_room_ids(params[:room_ids])
      redirect_to hotel_reservation_path(@hotel, @reservation), notice: "Reserva criada. Adicione os hóspedes."
    else
      @available_rooms = @hotel.rooms.order(:number)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @available_rooms = @hotel.rooms.order(:number)
  end

  def update
    if @reservation.update(reservation_params)
      @reservation.reservation_rooms.destroy_all
      assign_room_ids(params[:room_ids])
      redirect_to hotel_reservation_path(@hotel, @reservation), notice: "Reserva atualizada."
    else
      @available_rooms = @hotel.rooms.order(:number)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @reservation.destroy
    redirect_to hotel_reservations_path(@hotel), notice: "Reserva removida."
  end

  def assign_rooms
    @reservation.reservation_rooms.destroy_all
    assign_room_ids(params[:room_ids])
    redirect_to hotel_reservation_path(@hotel, @reservation), notice: "Quartos atualizados."
  end

  private

  def set_hotel
    @hotel = Hotel.find(params[:hotel_id])
  end

  def set_reservation
    @reservation = @hotel.reservations.find(params[:id])
  end

  def reservation_params
    params.require(:reservation).permit(:check_in, :check_out, :status, :notes)
  end

  def filter_params
    params.permit(
      :status,
      check_in: [:gte, :lte],
      check_out: [:gte, :lte]
    ).to_h
  end

  def assign_room_ids(room_ids)
    return unless room_ids.present?
    room_ids.reject(&:blank?).each do |room_id|
      room = @hotel.rooms.find_by(id: room_id)
      @reservation.reservation_rooms.find_or_create_by(room: room) if room
    end
  end
end
