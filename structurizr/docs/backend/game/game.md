![](embed:backend-overview)


## Structure and definition of a game
A game consists of a series of minigames that are played
by a party. These relations can also be seen in the following class
diagram.

```plantuml
@startuml

class ClientRepository {
}
class PartyRepository {
}
class Client {
  Party: Party
}
class Party {
  Host: Client
}
class Game {
}
abstract GameState {
}
abstract PartyPrep {
}
abstract Minigame {
  update: void
}
class CrazyCountingMinigame {
}

ClientRepository  -d-o Client : "Has a list of"
PartyRepository -d-o Party : "Has a list of"

Client -r-> Party
Party -l-> Client
Game -.-> Client : "Pointers to"

Party --> Game : "Has a"
Game *-- GameState : "Has a list of"
Game o-- Minigame : "Has a queue of"

GameState <|-r- PartyPrep
Minigame --|> GameState
Minigame <|-r- CrazyCountingMinigame

@enduml

```
