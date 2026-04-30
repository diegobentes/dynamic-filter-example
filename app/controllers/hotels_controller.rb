class HotelsController < ApplicationController
  include Sortable
  include Pageable

  before_action :set_hotel, only: [:show, :edit, :update, :destroy]

  def index
    collection = Hotel
      .filter_by(filter_params)
      .then { |q| apply_order(q, default_col: "name", default_dir: "asc") }

    @hotels = paginate(collection)
  end

  def show
  end

  def new
    @hotel = Hotel.new
  end

  def create
    @hotel = Hotel.new(hotel_params)
    if @hotel.save
      redirect_to @hotel, notice: "Hotel criado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @hotel.update(hotel_params)
      redirect_to @hotel, notice: "Hotel atualizado com sucesso."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @hotel.destroy
    redirect_to hotels_path, notice: "Hotel removido."
  end

  private

  def set_hotel
    @hotel = Hotel.find(params[:id])
  end

  def hotel_params
    params.require(:hotel).permit(:name, :address, :city, :state, :phone, :stars)
  end

  def filter_params
    params.permit(:name, :city, :state, stars: [:eq]).to_h
  end
end
