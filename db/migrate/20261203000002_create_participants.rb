class CreateParticipants < ActiveRecord::Migration[8.0]
  def change
    create_table :participants do |t|
      t.references :room, null: false, foreign_key: { on_delete: :cascade }
      t.string :name, null: false
      t.string :vote
      t.boolean :spectator, null: false, default: false
      t.timestamps
    end
    add_index :participants, [ :room_id, :name ], unique: true
  end
end
