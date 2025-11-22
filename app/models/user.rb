class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :created_games, class_name: 'Game', foreign_key: 'creator_id'
  has_many :game_participants
  has_many :games, through: :game_participants
  has_many :guesses
  has_many :game_messages

  validates :email, presence: true, uniqueness: true
end
