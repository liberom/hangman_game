# Hangman Multiplayer Game

A real-time multiplayer word-guessing game built with Ruby on Rails, ActionCable, and Tailwind CSS. Players can create game rooms, join existing games, and compete in real-time to guess secret words while chatting with other participants.

## Features

- **Real-time Multiplayer**: Uses ActionCable WebSockets for instant updates
- **Game Rooms**: Create and manage game rooms with customizable difficulty
- **Dynamic Word Progress**: Visual display of guessed and unguessed letters
- **Chat System**: In-game chat for players to communicate
- **Game States**: Waiting, in-progress, and finished states
- **Difficulty Levels**: Easy, medium, and hard word difficulties
- **Player Scoring**: Track correct and incorrect guesses
- **Authentication**: Devise for user authentication

## Tech Stack

- **Backend**: Rails 7.2, Ruby 3.3.5
- **Database**: PostgreSQL
- **Real-time**: ActionCable (WebSockets)
- **Frontend**: Tailwind CSS, Stimulus.js
- **Authentication**: Devise

## Setup

### Prerequisites
- Ruby 3.3.5
- Rails 7.2
- PostgreSQL 12+
- Node.js/npm

### Installation

1. Clone the repository
```bash
cd hangman_game
```

2. Install dependencies
```bash
bundle install
npm install
```

3. Setup database
```bash
rails db:create
rails db:migrate
rails db:seed
```

4. Start the development server
```bash
bin/dev
```

This command runs both Rails server and Tailwind CSS compiler concurrently.

## Project Structure

### Models
- **User**: Player account with Devise authentication
- **Game**: Game instance with word, difficulty, and status
- **GameParticipant**: Links users to games with roles (creator vs guesser)
- **Guess**: Individual letter guesses in a game
- **GameMessage**: Chat messages in a game

### Controllers
- **GamesController**: Manages game creation, joining, and display
- **ApplicationController**: Base controller with authentication helpers

### Channels
- **GameRoomChannel**: ActionCable channel for real-time game updates

### Views
- **games/index**: List available and user's games
- **games/new**: Create new game form
- **games/show**: Main game interface with board and chat

### JavaScript
- **game_controller**: Stimulus controller for game interactions and WebSocket handling

## Game Flow

1. **Create Game**: User creates a game with word, category, and difficulty
2. **Waiting State**: Game waits for other players to join
3. **Join Game**: Other users join the game
4. **Start Game**: Creator starts the game when ready
5. **In Progress**: Players guess letters to reveal the word
6. **Finished**: Game ends when word is guessed or max wrong guesses reached

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/games` | List all games |
| GET | `/games/new` | New game form |
| POST | `/games` | Create game |
| GET | `/games/:id` | Show game |
| POST | `/games/:id/join` | Join game |
| POST | `/games/:id/start` | Start game |
| POST | `/games/:id/messages` | Send chat message |

## WebSocket Events

### Sent to Server
- `guess`: Send a letter guess

### Received from Server
- `guess`: Another player guessed a letter
- `game_state`: Game state updated
- `game_over`: Game has ended
- `error`: Error message
- `message`: Chat message

## Deployment

### Render.com

1. Push code to GitHub
2. Connect repository to Render
3. Set environment variables:
   - `RAILS_MASTER_KEY`: From `config/master.key`
   - `REDIS_URL`: Provided by Render
   - `DATABASE_URL`: Provided by Render
4. Create PostgreSQL database
5. Run migrations during build

Environment variables can be set in Render dashboard under Environment.

### Production Checklist

- [ ] Update `config/environments/production.rb` with proper host
- [ ] Generate new credentials: `rails credentials:edit`
- [ ] Test ActionCable WebSocket connection
- [ ] Set up Redis for production (required for ActionCable)
- [ ] Configure CORS if using separate frontend
- [ ] Run security audit: `bundle audit`

## Development

### Create a test game
```ruby
user = User.create!(email: "test@example.com", password: "password123")
game = user.created_games.create!(
  word: "hangman",
  category: "Games",
  difficulty: "medium",
  max_wrong_guesses: 6
)
```

### Run tests
```bash
rails test
rails test test/models/game_test.rb
```

## Future Enhancements

- [ ] Single-player mode with AI
- [ ] Word categories and custom word lists
- [ ] Player statistics and leaderboard
- [ ] Themed word categories (animals, countries, etc.)
- [ ] Game invitations via email
- [ ] Mobile app (React Native)
- [ ] Game history and replays
- [ ] Achievement/badge system

## Known Limitations

- Real-time chat messages don't sync via WebSocket (currently HTTP POST)
- Word progress updates require page refresh
- No persistence of game state across server restarts

## License

MIT
