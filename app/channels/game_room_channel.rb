class GameRoomChannel < ApplicationCable::Channel
  def subscribed
    begin
      game = Game.find(params[:game_id])
      Rails.logger.info("GameRoomChannel subscribed - game_id: #{game.id}, user: #{current_user.email}")
      stream_for game
      Rails.logger.info("GameRoomChannel streaming established for game #{game.id}")
    rescue => e
      Rails.logger.error("GameRoomChannel subscription error: #{e.message}")
      Rails.logger.error(e.backtrace.join("\n"))
      reject_subscription
    end
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end

  def guess(data)
    begin
      game = Game.find(params[:game_id])
      user = current_user

      Rails.logger.info("Guess received: letter=#{data['letter']}, game_id=#{game.id}, user=#{user.email}")

      # Check if letter already guessed
      if game.guesses.exists?(letter: data['letter'].downcase)
        broadcast_error(game, ["That letter has already been guessed"])
        return
      end

      guess = Guess.new(game: game, user: user, letter: data['letter'].downcase)
      if guess.save
        Rails.logger.info("Guess saved successfully: #{guess.letter}")
        broadcast_guess(game, guess)
        check_game_state(game)
      else
        Rails.logger.error("Guess save failed: #{guess.errors.full_messages}")
        broadcast_error(game, guess.errors.full_messages)
      end
    rescue => e
      Rails.logger.error("Error in guess: #{e.message}")
      Rails.logger.error(e.backtrace.join("\n"))
      broadcast_error(game, ["An error occurred while processing your guess"])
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

    # Update the game's wrong_guesses_count
    game.update(wrong_guesses_count: wrong_count)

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
