![](embed:frontend-overview)

## Dynamic game view

The game view is a dynamic view that shows the current state of the game. It is updated in real-time as the game progresses. The game view is divided into two main sections: the host view and the player view.

The host view receives the game state from the server and displays it in a way that is easy to understand. The host view also allows the host to control the game, such as starting and pausing the game.

The player view is displayed on the players' devices and shows the current state of the game. The player view is updated in real-time as the game progresses, allowing players to see the current state of the game at all times. The player view also allows players to interact with the game.

The game view is loaded based on the game state received from the server. The game state contains the name of the game, using the game name the game view is loaded. This allows the game view to be dynamic and easily updated as new games are added to the system.

## Technical details

The game view is loading the host/player view based on the game name. The game name is sent by the server to the client, and the client loads the corresponding view. The game view is built using Vue.js, and updates are handled by a exposed update function. The update function is called by the server when the game state changes, and the game view is updated accordingly.

### Folder structure

For each game, there is a folder in the `game-view` directory. The folder contains the host and player view for the game. The host view is loaded when the host is viewing the game, and the player view is loaded when the players are viewing the game. These views are thus called `hostView.vue` and `playerView.vue`.
