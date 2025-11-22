class Guess < ApplicationRecord
  belongs_to :game
  belongs_to :user

  validates :game_id, :user_id, :letter, presence: true
  validates :letter, length: { is: 1 }, format: { with: /\A[a-z]\z/i, message: 'must be a single letter' }
  validates :letter, uniqueness: { scope: :game_id, message: 'already guessed in this game' }
end
