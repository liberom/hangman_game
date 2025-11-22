# Hangman Game - Local Setup Guide

This guide walks you through setting up the Hangman Multiplayer Game on your local machine for testing and development.

## Prerequisites

Before you begin, ensure you have installed:

- **Ruby 3.3.5** - [Download](https://www.ruby-lang.org/en/downloads/)
- **PostgreSQL 12+** - [Download](https://www.postgresql.org/download/)
- **Node.js 18+** - [Download](https://nodejs.org/)
- **Git** - [Download](https://git-scm.com/)

### Verify Installations

```bash
ruby --version        # Should be 3.3.5
rails --version       # Should be 7.2+
psql --version        # Should be PostgreSQL 12+
node --version        # Should be 18+
npm --version         # Should be 9+
```

## Step-by-Step Setup

### 1. Navigate to Project Directory

```bash
cd hangman_game
```

### 2. Install Ruby Gems

```bash
bundle install
```

This installs all Ruby dependencies including Rails, Devise, PostgreSQL adapter, and more.

### 3. Install JavaScript Dependencies

```bash
npm install
```

This installs frontend dependencies like Tailwind CSS and Stimulus.js.

### 4. Configure Database

**PostgreSQL Setup** (if not already running):

On **macOS** (with Homebrew):
```bash
brew services start postgresql
```

On **Linux** (Ubuntu/Debian):
```bash
sudo service postgresql start
```

On **Windows**:
- Use PostgreSQL installer or pgAdmin

### 5. Create and Migrate Database

```bash
rails db:create
rails db:migrate
```

This creates the PostgreSQL database and sets up all tables.

### 6. Start the Development Server

```bash
bin/dev
```

This command uses Foreman to run:
- Rails server on `http://localhost:3000`
- Tailwind CSS compiler (auto-rebuild on changes)

### 7. Access the Application

Open your browser and visit:
```
http://localhost:3000
```

## Testing the Game

### Create Test Users

1. Click "Sign Up" on the homepage
2. Create a user with email and password
3. Repeat to create a second test user

### Test Game Flow

**User 1:**
1. Click "Create New Game"
2. Enter:
   - Secret Word: `rails`
   - Category: `Programming`
   - Difficulty: `Medium`
   - Max Wrong Guesses: `6`
3. Click "Create Game"
4. Share the game ID with another user (or copy the URL)

**User 2:**
1. In an incognito/private window, log in with a different account
2. Find the waiting game and click "Join Game"
3. Wait for User 1 to click "Start Game"

**Playing:**
1. Both players can now see the game board
2. User 2 (guesser) enters letters to guess the word
3. Watch the word progress update in real-time
4. Chat with other players in the chat sidebar
5. Game ends when word is guessed or max wrong guesses reached

## Troubleshooting

### PostgreSQL Connection Error
```
connection to server on socket ... failed: No such file or directory
```

**Solution:**
```bash
# Check if PostgreSQL is running
psql --version

# Start PostgreSQL
brew services start postgresql  # macOS
sudo service postgresql start   # Linux

# Try connecting
psql -U postgres
```

### Port 3000 Already in Use

```bash
# Kill the process using port 3000
lsof -ti:3000 | xargs kill -9

# Or use a different port
rails s -p 3001
```

### Missing Dependencies

```bash
# Update and reinstall gems
bundle update
bundle install

# Update npm packages
npm update
npm install
```

### ActionCable Not Working

Make sure Redis is available for development:
```bash
# Check config/cable.yml
# Development uses 'async' adapter (no Redis needed)
# Test and production use Redis
```

## Development Commands

```bash
# Run Rails server + Tailwind compiler
bin/dev

# Only Rails server
rails s

# Only Tailwind compiler
rails tailwindcss:watch

# Run tests
rails test
rails test test/models/game_test.rb

# Open Rails console
rails console

# View all routes
rails routes

# Generate new migration
rails generate migration AddFieldToGames

# Rollback last migration
rails db:rollback
```

## Database Commands

```bash
# Create database
rails db:create

# Run migrations
rails db:migrate

# Rollback migrations
rails db:rollback
rails db:rollback STEP=3

# Reset database (drops, creates, migrates)
rails db:reset

# Seed database
rails db:seed

# See migration status
rails db:migrate:status
```

## Project Structure Overview

```
hangman_game/
├── app/
│   ├── channels/              # ActionCable WebSocket channels
│   ├── controllers/           # Request handlers
│   ├── models/                # Database models
│   ├── views/                 # ERB templates
│   └── javascript/controllers/# Stimulus.js controllers
├── config/
│   ├── routes.rb             # URL routing
│   ├── database.yml          # Database config
│   ├── cable.yml             # ActionCable config
│   └── credentials.yml.enc   # Encrypted secrets
├── db/
│   ├── migrate/              # Database migrations
│   └── seeds.rb              # Initial data
├── test/                      # Test files
└── public/                    # Static files
```

## Next Steps

- **Read the README.md** for API documentation and features
- **Explore the code** in `app/models`, `app/controllers`, and `app/channels`
- **Write tests** to verify game logic
- **Deploy to Render** using the deployment guide in README.md

## Common Issues & Solutions

### Issue: "Could not find a JavaScript runtime"
**Solution:** Install Node.js from https://nodejs.org/

### Issue: Database already exists
**Solution:**
```bash
rails db:drop
rails db:create
rails db:migrate
```

### Issue: Stimulus controller not loading
**Solution:** Restart Rails server after creating new controllers:
```bash
# Press Ctrl+C to stop
# Then run: bin/dev
```

### Issue: Tailwind CSS not updating
**Solution:** Clear the build cache:
```bash
rm -rf app/assets/builds
bin/rails tailwindcss:build
```

## Support

For issues or questions:
1. Check the README.md file
2. Review the Rails logs: `tail -f log/development.log`
3. Check browser console for JavaScript errors (F12)
4. Look at test files for usage examples

Happy coding! 🎮
