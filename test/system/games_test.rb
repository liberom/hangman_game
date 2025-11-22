require "application_system_test_case"

class GamesTest < ApplicationSystemTestCase
  def setup
    @user = User.create!(email: "test@example.com", password: "password123", password_confirmation: "password123")
  end

  def test_single_player_game_flow
    # Sign in
    visit new_user_session_path
    fill_in "user_email", with: "test@example.com"
    fill_in "user_password", with: "password123"
    click_button "Log in"

    # Should be redirected to games index
    assert_current_path games_path

    # Create a new game
    click_link "Create New Game"
    assert_current_path new_game_path

    # Fill in game details
    fill_in "game_word", with: "hello"
    fill_in "game_category", with: "Testing"
    select "Medium", from: "game_difficulty"
    fill_in "game_max_wrong_guesses", with: "6"
    click_button "Create Game"

    # Should be redirected to game show page
    assert_current_path game_path(Game.last)

    # Should see single-player mode message
    assert_text "Single-Player Mode"
    assert_button "Start Game"

    # Start the game
    click_button "Start Game"

    # Should see the word progress and guess input
    assert_text "Word Progress"
    assert_field "letter"
    assert_button "Guess"

    # Make a guess
    fill_in "letter", with: "e"
    click_button "Guess"

    # Should see the guessed letter
    assert_text "E"

    # Try another guess
    fill_in "letter", with: "l"
    click_button "Guess"

    # Should see progress updated
    assert_text "_ E _ _ _" # or similar based on implementation
  end

  def test_cannot_join_own_game
    visit new_user_session_path
    fill_in "user_email", with: "test@example.com"
    fill_in "user_password", with: "password123"
    click_button "Log in"

    # Create a game
    click_link "Create New Game"
    fill_in "game_word", with: "secret"
    fill_in "game_category", with: "Testing"
    select "Easy", from: "game_difficulty"
    fill_in "game_max_wrong_guesses", with: "6"
    click_button "Create Game"

    # Should not see join button for own game
    assert_no_button "Join Game"
  end

  def test_sign_out
    visit new_user_session_path
    fill_in "user_email", with: "test@example.com"
    fill_in "user_password", with: "password123"
    click_button "Log in"

    # Should see Sign Out button in navbar
    assert_link "Sign Out"

    # Click Sign Out
    click_link "Sign Out"

    # Should be back at login page
    assert_current_path new_user_session_path

    # Should see Sign In button
    assert_link "Sign In"
  end
end
