Welcome to the PeopleParty wiki!

## Domain
In this wiki you'll see lots of terms being used, we defined these terms in the following domain diagram.
![image](domain.svg)

## Definitions
In documents and in technical documentations we use, there can be confusion between what a Game or MiniGame means in our project. To prevent this, we explain our definitions:
| Definition | Explanation |
|---|---|
| Game | The main 'game', it contains the MiniGames, the leaderboard, the game settings (just loop for now) and handles the switching between MiniGames. |
| Party | Contains all the players and handles connection/disconnection  |
| MiniGame | A playable MiniGame like CrazyCounting or MemoryMixer, it contains a introduction screen, actual minigame and the minigame result. |
| PartyPrep | The screen you see after hosting a party and before MiniGames are played. |
| CONFETTI | The name for our base structure that contains the websocket connection, handles the connection between server and clients (host or player) and handles the serialization and deserialization of the payloads send during the communication. |

## Sequence Diagram
This diagram explains the events between the server and client and what payloads will be send, an explanation of what the payloads contain is written further down on this page.
```plantuml
@startuml
Client -> Server: Clicks on host
Server -> Server: Starts a game
Server --> Client: Send party prep information

Client -> Server: Clicks on start game
Server -> Server: Starts a minigame
Client <-- Server: Sends minigame specific host data

Server -> Server: Minigame ends
Client <-- Server: Send global leaderboard
Server -> Server: Waits 10s before next minigame
Client --> Server: Skip leaderboard
Server -> Server: (repeat) starts a minigame
@enduml
```

## Payloads
Explanation of what the payloads contain with examples.
| Payload | Explanation |
|---|---|
| Join | This is what the player recieves after connecting to a party. ([example](https://github.com/Kraanter/PeopleParty/blob/main/schemes/payloadtypes/JoinPayloadType.fbs)) |
| Host | What the host recieves after clicking on 'host', it recieves the room code. ([example](https://github.com/Kraanter/PeopleParty/blob/main/schemes/payloadtypes/HostPayloadType.fbs)) |
| PartyPrep | Contains information about the party before the minigames start, like what players are connected to the party. ([example](https://github.com/Kraanter/PeopleParty/blob/main/schemes/payloadtypes/PartyPrepPayloadType.fbs)) |
| GameState / MiniGame data | Contains information about the minigame itself, this is MiniGame specific. For example CrazyCounting [host]() or [player](https://github.com/Kraanter/PeopleParty/blob/main/schemes/minigamedata/CrazyCounting/CrazyCountingPlayerUpdatePayload.fbs) payload |
| Leaderboard | Contains information about the position of each players and how many points they have. ([example](https://github.com/Kraanter/PeopleParty/blob/main/schemes/payloadtypes/LeaderboardPayloadType.fbs)) |
