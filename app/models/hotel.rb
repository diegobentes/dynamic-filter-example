class Hotel < ApplicationRecord
  include Filterable

  has_many :rooms, dependent: :destroy
  has_many :reservations, dependent: :destroy

  validates :name, presence: true
  validates :stars, inclusion: { in: 1..5 }, allow_nil: true
end
