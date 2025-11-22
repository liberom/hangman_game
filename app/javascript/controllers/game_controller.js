import { Controller } from "@hotwired/stimulus"
import * as ActionCable from "@rails/actioncable"

export default class extends Controller {
  static targets = ["letterInput", "wordProgress", "chatMessages"]

  connect() {
    const gameId = this.element.dataset.gameId
    console.log('GameController connecting with gameId:', gameId)

    this.connectionEstablished = false

    try {
      this.cable = ActionCable.createConsumer()
      console.log('Cable created successfully')

      this.subscription = this.cable.subscriptions.create(
        { channel: "GameRoomChannel", game_id: gameId },
        {
          connected: () => {
            this.connectionEstablished = true
            console.log('✓ ActionCable connected to GameRoomChannel')
            this.handleConnected()
          },
          received: (data) => {
            console.log('✓ Message received from server:', data)
            this.handleMessage(data)
          },
          disconnected: () => {
            this.connectionEstablished = false
            console.warn('⚠ ActionCable disconnected')
            this.handleDisconnected()
          },
          rejected: () => {
            this.connectionEstablished = false
            console.error('✗ Subscription to GameRoomChannel was rejected by server')
          }
        }
      )
      console.log('Subscription object created for game:', gameId)
    } catch (error) {
      console.error('Error creating ActionCable subscription:', error)
    }
  }

  disconnect() {
    if (this.subscription) {
      this.cable.subscriptions.remove(this.subscription)
    }
  }

  handleConnected() {
    console.log("Connected to game room")
  }

  handleDisconnected() {
    console.log("Disconnected from game room")
  }

  handleMessage(data) {
    console.log("Received message:", data)

    switch(data.type) {
      case 'guess':
        this.handleGuess(data)
        break
      case 'game_over':
        this.handleGameOver(data)
        break
      case 'game_state':
        this.handleGameState(data)
        break
      case 'error':
        this.handleError(data)
        break
      case 'message':
        this.handleChatMessage(data)
        break
    }
  }

  handleGuess(data) {
    // Update word progress (can be done via page refresh or additional data)
    console.log(`${data.user} guessed: ${data.letter}`)
    // Reload page to update UI with new guess
    setTimeout(() => location.reload(), 500)
  }

  handleGameState(data) {
    console.log(`Wrong count: ${data.wrong_count}`)
    // Reload to update the UI with new wrong count
    setTimeout(() => location.reload(), 500)
  }

  handleGameOver(data) {
    // Reload first to display the hangman, then show alert
    location.reload()
    setTimeout(() => {
      alert(`Game Over! Result: ${data.result}. Word was: ${data.word}`)
    }, 1500)
  }

  handleError(data) {
    alert(`Error: ${data.messages.join(', ')}`)
  }

  handleChatMessage(data) {
    const chatDiv = this.chatMessagesTarget
    const messageEl = document.createElement('div')
    messageEl.className = 'mb-2 text-sm'
    messageEl.innerHTML = `<span class="font-semibold">${data.user}:</span> <span>${data.content}</span>`
    chatDiv.appendChild(messageEl)
    chatDiv.scrollTop = chatDiv.scrollHeight
  }

  guess(event) {
    console.log('guess event triggered, key:', event.key)
    if (event.key === 'Enter') {
      this.submitGuess()
    }
  }

  submitGuess() {
    console.log('submitGuess called')
    const letter = this.letterInputTarget.value.trim().toLowerCase()
    console.log('Letter value:', letter, 'Length:', letter.length)

    if (!letter || letter.length !== 1) {
      console.warn('Invalid input - empty or not single character')
      alert('Please enter a single letter')
      return
    }

    if (!/[a-z]/.test(letter)) {
      console.warn('Invalid letter - not a-z:', letter)
      alert('Please enter a valid letter')
      return
    }

    console.log('Subscription exists:', !!this.subscription)
    console.log('Connection established:', this.connectionEstablished)

    if (!this.subscription) {
      console.error('✗ No subscription available - game may not be in progress')
      alert('Not connected to game. Please refresh the page.')
      return
    }

    if (!this.connectionEstablished) {
      console.warn('⚠ Subscription exists but connection not yet established. Waiting...')
      alert('Still connecting to game server. Please try again in a moment.')
      return
    }

    console.log('Sending guess via ActionCable:', letter)
    console.log('Subscription state:', this.subscription)
    this.subscription.send({ action: "guess", letter: letter })
    this.letterInputTarget.value = ''
  }

  sendMessage(event) {
    event.preventDefault()
    const form = event.target
    const input = form.querySelector('input[name="message"]')
    const message = input.value.trim()

    if (!message) {
      alert('Please enter a message')
      return
    }

    // Send message via fetch to avoid page reload
    const gameId = this.element.dataset.gameId
    fetch(`/games/${gameId}/messages`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
      },
      body: JSON.stringify({ message: message })
    })
    .then(response => response.json())
    .catch(error => console.error('Error:', error))

    input.value = ''
  }
}
