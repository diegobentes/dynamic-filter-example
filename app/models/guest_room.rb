class GuestRoom < ApplicationRecord
  belongs_to :guest
  belongs_to :room

  validates :room_id, uniqueness: { scope: :guest_id }
end
