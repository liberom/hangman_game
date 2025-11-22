class GameRoomChannel < ApplicationCable::Channel
  def subscribed
    game = Game.find(params[:game_id])
    stream_for game
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end

  def guess(data)
    game = Game.find(params[:game_id])
    user = current_user

    guess = Guess.new(game: game, user: user, letter: data['letter'].downcase)
    if guess.save
      broadcast_guess(game, guess)
      check_game_state(game)
    else
      broadcast_error(game, guess.errors.full_messages)
    end
  end

  private

  def broadcast_guess(game, guess)
    broadcast_to(game, { type: 'guess', letter: guess.letter, user: guess.user.email })
  end

  def broadcast_error(game, errors)
    broadcast_to(game, { type: 'error', messages: errors })
  end

  def check_game_state(game)
    word = game.word
    guesses = game.guesses.pluck(:letter)
    wrong_count = guesses.count { |g| !word.downcase.include?(g) }

    if wrong_count >= game.max_wrong_guesses
      game.update(status: :finished)
      broadcast_to(game, { type: 'game_over', result: 'lost', word: word })
    elsif (word.downcase.split('') - guesses).empty?
      game.update(status: :finished)
      broadcast_to(game, { type: 'game_over', result: 'won', word: word })
    else
      broadcast_to(game, { type: 'game_state', wrong_count: wrong_count })
    end
  end
end
