class CreateRooms < ActiveRecord::Migration[8.0]
  def change
    create_table :rooms do |t|
      t.string :name, null: false
      t.string :slug, null: false, index: { unique: true }
      t.string :deck, null: false, default: "fibonacci"
      t.boolean :revealed, null: false, default: false
      t.integer :round, null: false, default: 1
      t.timestamps
    end
  end
end
