class GameMessage < ApplicationRecord
  belongs_to :game
  belongs_to :user

  validates :game_id, :user_id, :content, presence: true
  validates :content, length: { minimum: 1, maximum: 500 }
end
