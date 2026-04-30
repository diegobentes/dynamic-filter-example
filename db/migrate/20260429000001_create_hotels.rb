class CreateHotels < ActiveRecord::Migration[8.1]
  def change
    create_table :hotels do |t|
      t.string :name, null: false
      t.string :address
      t.string :city
      t.string :state, limit: 2
      t.string :phone
      t.integer :stars, default: 3

      t.timestamps
    end
  end
end
