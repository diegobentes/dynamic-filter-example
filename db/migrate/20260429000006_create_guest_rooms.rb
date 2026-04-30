class CreateGuestRooms < ActiveRecord::Migration[8.1]
  def change
    create_table :guest_rooms do |t|
      t.references :guest, null: false, foreign_key: true
      t.references :room, null: false, foreign_key: true

      t.timestamps
    end

    add_index :guest_rooms, [ :guest_id, :room_id ], unique: true
  end
end
