class GameParticipant < ApplicationRecord
  belongs_to :game
  belongs_to :user

  validates :game_id, :user_id, presence: true
  validates :user_id, uniqueness: { scope: :game_id, message: 'can only join a game once' }
  validate :cannot_join_own_game

  private

  def cannot_join_own_game
    errors.add(:user_id, 'cannot join your own game') if game&.creator_id == user_id
  end
end
