class CreateGameParticipants < ActiveRecord::Migration[7.2]
  def change
    create_table :game_participants do |t|
      t.references :game, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.boolean :is_guesser, default: true
      t.integer :score, default: 0

      t.timestamps
    end

    add_index :game_participants, [:game_id, :user_id], unique: true
  end
end
