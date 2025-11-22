class GamesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_game, only: [:show, :join, :start]

  def index
    @waiting_games = Game.where(status: :waiting)
    @my_games = current_user.games.includes(:creator)
    @created_games = current_user.created_games
  end

  def new
    @game = Game.new
  end

  def create
    @game = Game.new(game_params)
    @game.creator = current_user
    @game.status = :waiting
    @game.wrong_guesses_count = 0

    if @game.save
      GameParticipant.create(game: @game, user: current_user, is_guesser: false)
      redirect_to @game, notice: 'Game created successfully. Waiting for players...'
    else
      render :new
    end
  end

  def show
    @participants = @game.game_participants.includes(:user)
    @guesses = @game.guesses.order(:created_at)
    @messages = @game.game_messages.order(:created_at).includes(:user)
    @word_progress = calculate_word_progress
  end

  def join
    if @game.status != :waiting
      redirect_to games_url, alert: 'Game is not accepting new players'
      return
    end

    participant = GameParticipant.new(game: @game, user: current_user, is_guesser: true)
    if participant.save
      redirect_to @game, notice: 'Joined game successfully!'
    else
      redirect_to games_url, alert: participant.errors.full_messages.join(', ')
    end
  end

  def start
    if @game.creator != current_user
      redirect_to @game, alert: 'Only the creator can start the game'
      return
    end

    # Check if there are any guessers, or allow single-player mode (creator as both creator and guesser)
    guesser_count = @game.game_participants.where(is_guesser: true).count

    if guesser_count < 1
      # Auto-add current user (creator) as a guesser for single-player testing
      GameParticipant.create(game: @game, user: current_user, is_guesser: true)
    end

    @game.update(status: :in_progress)
    redirect_to @game, notice: 'Game started!'
  end

  def create_message
    message = @game.game_messages.new(user: current_user, content: params[:message])
    if message.save
      render json: { success: true }
    else
      render json: { success: false, errors: message.errors.full_messages }, status: :unprocessable_content
    end
  end

  private

  def set_game
    @game = Game.find(params[:id])
  end

  def game_params
    params.require(:game).permit(:word, :difficulty, :category, :max_wrong_guesses)
  end

  def calculate_word_progress
    word = @game.word
    guesses = @game.guesses.pluck(:letter)
    word.downcase.split('').map { |letter| guesses.include?(letter) ? letter : '_' }.join(' ')
  end
end
