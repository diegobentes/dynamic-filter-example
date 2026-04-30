class CreateGuests < ActiveRecord::Migration[8.1]
  def change
    create_table :guests do |t|
      t.references :reservation, null: false, foreign_key: true
      t.string :name, null: false
      t.string :email
      t.string :phone
      t.string :document
      t.string :document_type, default: "cpf"

      t.timestamps
    end
  end
end
