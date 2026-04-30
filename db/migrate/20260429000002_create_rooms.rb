class CreateRooms < ActiveRecord::Migration[8.1]
  def change
    create_table :rooms do |t|
      t.references :hotel, null: false, foreign_key: true
      t.string :number, null: false
      t.string :room_type, null: false, default: "double"
      t.integer :capacity, null: false, default: 2
      t.decimal :price_per_night, precision: 10, scale: 2, null: false
      t.text :description

      t.timestamps
    end

    add_index :rooms, [ :hotel_id, :number ], unique: true
  end
end
