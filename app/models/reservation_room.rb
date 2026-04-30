class ReservationRoom < ApplicationRecord
  belongs_to :reservation
  belongs_to :room

  validates :room_id, uniqueness: { scope: :reservation_id }
end
