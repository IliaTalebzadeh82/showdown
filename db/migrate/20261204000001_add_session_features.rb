class AddSessionFeatures < ActiveRecord::Migration[8.0]
  def change
    change_table :participants do |t|
      t.string :avatar
      t.integer :online_count, null: false, default: 0
    end

    change_table :rooms do |t|
      t.string :story
      t.integer :voting_rounds, null: false, default: 1 # rounds spent on the current story
      t.datetime :timer_ends_at
      t.references :facilitator, foreign_key: { to_table: :participants, on_delete: :nullify }
    end

    create_table :estimates do |t|
      t.references :room, null: false, foreign_key: { on_delete: :cascade }
      t.string :story
      t.string :points, null: false
      t.string :deck, null: false
      t.json :votes, null: false, default: {} # { "Alice" => "5", ... } at the final reveal
      t.integer :rounds, null: false, default: 1
      t.boolean :consensus, null: false, default: false
      t.timestamps
    end
  end
end
