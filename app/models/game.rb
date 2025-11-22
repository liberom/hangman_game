class Game < ApplicationRecord
  belongs_to :creator, class_name: 'User'
  has_many :game_participants, dependent: :destroy
  has_many :players, through: :game_participants, source: :user
  has_many :guesses, dependent: :destroy
  has_many :game_messages, dependent: :destroy

  enum :status, { waiting: 'waiting', in_progress: 'in_progress', finished: 'finished' }
  enum :difficulty, { easy: 'easy', medium: 'medium', hard: 'hard' }

  validates :word, :difficulty, :category, :max_wrong_guesses, presence: true
  validates :wrong_guesses_count, numericality: { greater_than_or_equal_to: 0 }
end
