class Guest < ApplicationRecord
  include Filterable

  DOCUMENT_TYPES = %w[cpf rg passport].freeze

  belongs_to :reservation
  has_many :guest_rooms, dependent: :destroy
  has_many :rooms, through: :guest_rooms

  validates :name, presence: true
  validates :document_type, inclusion: { in: DOCUMENT_TYPES }, allow_blank: true

  def assigned_room
    rooms.where(id: reservation.rooms).first
  end
end
