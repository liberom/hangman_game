import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["letterInput", "wordProgress", "chatMessages"]

  connect() {
    const gameId = this.element.dataset.gameId
    this.cable = ActionCable.createConsumer()
    this.subscription = this.cable.subscriptions.create(
      { channel: "GameRoomChannel", game_id: gameId },
      {
        connected: () => this.handleConnected(),
        received: (data) => this.handleMessage(data),
        disconnected: () => this.handleDisconnected()
      }
    )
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
  }

  handleGameOver(data) {
    alert(`Game Over! Result: ${data.result}. Word was: ${data.word}`)
    setTimeout(() => location.reload(), 1000)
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
    if (event.key === 'Enter') {
      this.submitGuess()
    }
  }

  submitGuess() {
    const letter = this.letterInputTarget.value.trim().toLowerCase()

    if (!letter || letter.length !== 1) {
      alert('Please enter a single letter')
      return
    }

    if (!/[a-z]/.test(letter)) {
      alert('Please enter a valid letter')
      return
    }

    if (!this.subscription) {
      alert('Error: Not connected to game. Please refresh the page.')
      console.error('No subscription available')
      return
    }

    console.log('Sending guess:', letter)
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
