class CreateGames < ActiveRecord::Migration[7.2]
  def change
    create_table :games do |t|
      t.string :status, default: 'waiting'
      t.string :word
      t.string :difficulty
      t.string :category
      t.integer :max_wrong_guesses, default: 6
      t.integer :wrong_guesses_count, default: 0
      t.references :creator, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :games, :status
  end
end
