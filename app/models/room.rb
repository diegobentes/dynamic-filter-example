class Room < ApplicationRecord
  include Filterable

  TYPES = %w[single double triple suite].freeze

  belongs_to :hotel
  has_many :reservation_rooms, dependent: :destroy
  has_many :reservations, through: :reservation_rooms
  has_many :guest_rooms, dependent: :destroy
  has_many :guests, through: :guest_rooms

  validates :number, presence: true, uniqueness: { scope: :hotel_id }
  validates :room_type, inclusion: { in: TYPES }
  validates :capacity, numericality: { greater_than: 0 }
  validates :price_per_night, numericality: { greater_than: 0 }

  def type_label
    I18n.t("room_types.#{room_type}", default: room_type.capitalize)
  end
end
