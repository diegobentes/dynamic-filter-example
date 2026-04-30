class Reservation < ApplicationRecord
  include Filterable

  STATUSES = %w[pending confirmed checked_in checked_out cancelled].freeze

  belongs_to :hotel
  has_many :reservation_rooms, dependent: :destroy
  has_many :rooms, through: :reservation_rooms
  has_many :guests, dependent: :destroy

  validates :check_in, presence: true
  validates :check_out, presence: true
  validates :status, inclusion: { in: STATUSES }
  validate :check_out_after_check_in

  def nights
    return 0 unless check_in && check_out
    (check_out - check_in).to_i
  end

  def total_price
    rooms.sum(:price_per_night) * nights
  end

  def status_label
    I18n.t("reservation_statuses.#{status}", default: status.humanize)
  end

  private

  def check_out_after_check_in
    return unless check_in && check_out
    errors.add(:check_out, "deve ser posterior ao check-in") if check_out <= check_in
  end
end
