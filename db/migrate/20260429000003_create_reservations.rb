class CreateReservations < ActiveRecord::Migration[8.1]
  def change
    create_table :reservations do |t|
      t.references :hotel, null: false, foreign_key: true
      t.date :check_in, null: false
      t.date :check_out, null: false
      t.string :status, null: false, default: "pending"
      t.text :notes

      t.timestamps
    end
  end
end
