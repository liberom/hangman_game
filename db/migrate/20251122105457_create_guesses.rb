class CreateGuesses < ActiveRecord::Migration[7.2]
  def change
    create_table :guesses do |t|
      t.references :game, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :letter

      t.timestamps
    end

    add_index :guesses, [:game_id, :letter], unique: true
  end
end
