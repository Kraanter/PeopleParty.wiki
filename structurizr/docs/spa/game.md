# Game

```plantuml
@startuml game
package "Game" {
  [Game Server]
  [Game Database]
  [Game Client]
}

[Game Server] --> [Game Database] : JDBC
[Game Server] --> [Game Client] : Websocket
@enduml
```