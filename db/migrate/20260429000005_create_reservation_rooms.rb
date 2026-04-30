class CreateReservationRooms < ActiveRecord::Migration[8.1]
  def change
    create_table :reservation_rooms do |t|
      t.references :reservation, null: false, foreign_key: true
      t.references :room, null: false, foreign_key: true

      t.timestamps
    end

    add_index :reservation_rooms, [ :reservation_id, :room_id ], unique: true
  end
end
