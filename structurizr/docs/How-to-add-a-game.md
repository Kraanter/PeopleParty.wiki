One of the main goals of this project is to provide an easy way to add minigames without adding or changing anything in the core of the project. Every minigame is a standalone set of `C++` game logic, `Vue` component to reflect your game state and `flatbuffers` schemas to determine what data needs to be sent. This page contains all the necessary information to make a minigame with our first minigame `Crazy counting` as an example.

## Setup
1. Fork this repository (Only the main branch is advised).
2. Follow [these steps](https://github.com/Kraanter/PeopleParty/blob/main/backend/readme.md) to make sure you can run the C++ backend.
3. And [these steps](https://github.com/Kraanter/PeopleParty/blob/main/frontend/README.md) to run the Vue frontend.

# Flatbuffer schema
Flatbuffer schemas are the backbone of this application, it defines all the data that is sent from the backend to the frontend or vice versa. 

> Flatbuffer schemas are explained in detail in the [Confetti](C.O.N.F.E.T.T.I.) documentation.

Inside the directory `schemes` are all the class interfaces for the data that is sent in the application, the message payload is dynamically typed to send all kinds of different messages, the main messagetypes are: `Join`, `Host`, `MiniGame`, `PartyPrep` and `Leaderboard`. The only messagetype the minigame interacts with is the [MiniGamePayloadType](https://github.com/Kraanter/PeopleParty/blob/main/schemes/payloadtypes/MiniGamePayloadType.fbs) inside the `payloadtypes` directory.


<details>
<summary>How to implement and examples</summary>

## Where to add your schema
To add schemas for a minigame a directory with the minigame name needs to be put inside the `minigamedata` directory, in this directory your schemas for the minigames are determined. It is important that the minigame schemas are like this: `schemes/minigamedata/{your_minigame_name}/*.fbs` because the `builder.sh` creates the message structure with the minigame included. The naming of the schemas are determined as followed: `{gamename}{recieving_client}{what_data}payload.fbs`, the `Payload` keyword is a must otherwise the messagebuilder cannot correctly build the files.

CrazyCounting schemas for example:
* [CrazyCountingHostEntitiesPayload.fbs](https://github.com/Kraanter/PeopleParty/blob/staging/schemes/minigamedata/CrazyCounting/CrazyCountingHostEntitiesPayload.fbs)
* [CrazyCountingPlayerInputPayload.fbs](https://github.com/Kraanter/PeopleParty/blob/staging/schemes/minigamedata/CrazyCounting/CrazyCountingPlayerInputPayload.fbs)
* [CrazyCountingPlayerUpdatePayload.fbs](https://github.com/Kraanter/PeopleParty/blob/staging/schemes/minigamedata/CrazyCounting/CrazyCountingPlayerUpdatePayload.fbs)

## Example
```
// CrazyCountingHostEntitiesPayload.fbs
table CrazyCountingHostEntitiesPayload {
  time_left: ulong;
  entities: [FBCrazyCountingEntity];
  submitted: [string];
}

table FBCrazyCountingEntity {
  x_pos: float;
  y_pos: float;
}

root_type CrazyCountingHostEntitiesPayload;
```
This example shows the `Entities` data for the minigame `CrazyCounting` that will be sent to the `Host`.

## Building your schema
After you made the schemas for your minigame, you need to build C++ and typescript files so you can actually use them to send data from the backend to frontend or vice versa. `Flatc` is used for this.
1. Download the [latest Flatc executable](https://github.com/google/flatbuffers/releases) from their GitHub and place it inside the root of the project.
2. Execute the command `npm run flatbuffers:all` or for linux/mac users: `npm run Linux:flatbuffers:all`.
This command will build all the flatbuffers schemas into c++ and typescript classes and moves them to the correct positions so they can be used to transfer data from the backend game loop to the frontend component.

## Checklist for adding your schema
- [ ] Your schemas are named like this: `{gamename}{recieving_client}{what_data}payload.fbs`.
- [ ] Your schemas are placed inside your `{gamename}` directory inside the `minigamedata` directory.
- [ ] C++ and Typescript files are generated and placed inside the frontend and backend directories.
</details>

---

# C++ game logic
This is where all the logic for your game takes place, the sending of your game updates and processing of the player inputs. 

<details>
<summary>How to implement and examples</summary>

## Where to add your classes
All minigame logic is inside the `minigames` directory separated with your `{minigame_name}` as parent directory.  
The naming for the main minigame file is `{minigame_name}_mini_game.h/cpp` and every other file in this directory should have the prefix `{minigame_name}_`.

## Implement from `MiniGame` base class
All minigames are implemented from a base class: 
```C++
// minigame.h
class MiniGame : public GameState {
public:
    MiniGame(Game *game);
    virtual void start_introduction() = 0;
    virtual void start_minigame() = 0;
    virtual void start_result() = 0;
    virtual std::vector<Client*> getMinigameResult() = 0;
    void start();
protected:
    void finished() override;
    void send_minigame_introduction(String game_name, String game_description)
protected:
    Timer timer;
    int introduction_time = 7 SECONDS;
};

// gamestate.h
class GameState {
public:
    GameState(Game* game);
    virtual void process_input(const MiniGamePayloadType* payload, Client* from) = 0;
    virtual void update(int delta_time) = 0;
    int update_interval;
    virtual void clients_changed() = 0;
protected:
    virtual void finished() = 0;
    Game* game;
};
```
Every minigame needs to implement the following functions:  
`process_input` (to handle player input).  
`update` (where game logic gets changed and new information gets send).  
`clients_changed` (to handle the join of a client mid game).  
`start_introduction` (to send the minigame instructions).  
`start_minigame` (to start the game timer and initialize the players).  
`start_results` (to send the outcome of the minigame before the leaderboard is shown).  
`getMiniGameResult` (to determine the ranking of the players in the minigame to update the leaderboard).

## Timer object
The minigame can make use of the timer object, this is a custom class to execute functions every X milliseconds (interval) or execute functions after X milliseconds (setTimeout).
```C++
class ThreadTimer {
public:
	ThreadTimer() : active(false) { }
	~ThreadTimer() { clear(); }
	void setInterval(std::function<void()> ptr, int timer);
	void setTimeout(std::function<void()> ptr, int timer);
	void clear();
private:
	void threadProcessInterval(std::function<void()> handler,int timeout);
	void threadProcessTimeout(std::function<void()> handler,int timeout);
private:
	bool active;
	std::mutex m;
	std::condition_variable cv;
};
```
This timer class can be used to start the minigame loop or delay an action by X milliseconds. On the last line of the `start_introdction` or `start_minigame` function, you can see an example of this.

> Known bug: The same timer object cannot be used with 2 different callback functions after each other when using the `startUpdateTimer` function. That is why the `crazycounting_mini_game` uses 3 different timers, one from the `minigame` and two self defined for the introduction viewstate and results viewstate.

## Examples
Examples of the implementation of all the functions when making a minigame.

Let's start with the `start_introduction` function because this is the first one that will be called.
```C++
// crazycounting_mini_game.cpp
void CrazyCounting_MiniGame::start_introduction() {
    update_interval = 500 MILLISECONDS;
    remaining_time = introduction_time; // default 7 SECONDS

    introduction_timer.setInterval([this]() { introduction_update(update_interval); }, update_interval);
}

void CrazyCounting_MiniGame::introduction_update(int delta_time) {
    remaining_time -= delta_time;

    if(remaining_time <= 0) {
        introduction_timer.stop();
        start_minigame();
        return;
    }
    // function from minigame.cpp
    send_minigame_introduction("crazyCounting", "Crazy Counting", "Count the entities as fast as you can and fill in the number on your phone!");
}
```
This will start a timer so every 500ms the introduction will be sent to the clients. When the timer is finished it will call the `start_minigame` function, this function will setup the minigame and start the update timer.
```C++
// crazycounting_mini_game.cpp
void CrazyCounting_MiniGame::start_minigame() {
    update_interval = 32 MILLISECONDS;
    remaining_time = 30 SECONDS;

    // add the players to the game
    for (Client* client : game->get_clients()) {
        if (client->isHost) {
            continue;
        }
        players[client->client_id] = CrazyCounting_Player(client->client_id, entity_count);
    }

    // add the moving entities to the game
    for (int i = 0; i < entity_count; i++) {
        entities.push_back(new CrazyCounting_Entity());
    }

    timer.setInterval([this]() { update(update_interval); }, update_interval);
}
```
All the entities get initialized and the timer will start, the timer will call the update function, in this case, every `32 milliseconds`. When the minigame is 'finished' it will call the `start_results` function, this will send the result of the minigame. In this case, it will send the actual amount and what the players guessed.
```C++
// crazycounting_mini_game.cpp
void CrazyCounting_MiniGame::start_result() {
    flatbuffers::FlatBufferBuilder builder;

    std::vector<flatbuffers::Offset<FBCrazyCountingResultPair>> results_buffer;
    for (auto& [_, player] : players) {
        auto result = CreateFBCrazyCountingResultPair(builder, 
            builder.CreateString(client_repository[player.client_id]->name), 
            player.get_count());
        
        results_buffer.push_back(result);
    }
    auto results_vector = builder.CreateVector(results_buffer);

    auto payload = CreateCrazyCountingResultPayload(builder, entity_count, results_vector);

    auto miniGame = builder.CreateString("crazyCounting");
    auto gameStatePayload = CreateMiniGamePayloadType(builder, miniGame, GameStateType_CrazyCountingResult,
                                                      GameStatePayload_CrazyCountingResultPayload, payload.Union());

    game->party->send_gamestate([](Client* client) { return client->party->host == client; }, builder, gameStatePayload.Union());
}
```
The `start_results` function also builds a flatbuffer message, every minigame needs to do this because every minigame result is different. the `start_introduction` function does not have to do this because the introduction for every minigame will be in the same format.  
Next up is how to process incoming messages from players:

```C++
// crazycounting_mini_game.cpp
void CrazyCounting_MiniGame::process_input(const MiniGamePayloadType* payload, Client* from) {
    switch(payload->gamestatetype()) {
        case GameStateType_CrazyCountingPlayerInput: {
            // Handle the input for the player
            break;
        }
    }
}
```
This function gets called every time `Confetti` receives a message from the frontend. The most important thing in this function is understanding the switch case of the gamestatetype. This is the type of the gamestate, this can have many cases and also cases for messages we send and other minigames. But we only have to handle the case that we will receive. so for example the cases `GameStateType_CrazyCountingPlayerInformation` and `GameStateType_CrazyCountingHostInformation` are part of the gameStateType enum but they will never be handled because only the backend will send these messages.

```C++
// crazycounting_mini_game.cpp
void CrazyCounting_MiniGame::update(int delta_time) {
    remaining_time -= delta_time;

    if(remaining_time <= 0) {
        timer.clear();
        start_result(); // Send minigame results

        results_timer.setTimeout([this]() {
            finished();
        }, 5 SECONDS);
        return;
    }

    for (CrazyCounting_Entity* entity: entities) {
        entity->update(delta_time);
    }
    send_entities(); // custom function to send information to host/players
}
```
The update function is your heart of the minigame, in this example we use it to update every entity (update positions), stop the timer if the remaining time is 0 and send the entities/gamestate to the frontend. When the timer reaches 0 the minigame is finished, you can than send the results of the minigame to the clients. After 5 seconds it will automatically call the finished function so the leaderboard can be shown and the gameloop can continue.

During a minigame a player can join the lobby, every minigame can decide what to do with this, perhaps they are allowed to join/participate mid-minigame.
```C++
// crazycounting_mini_game.cpp
void CrazyCounting_MiniGame::clients_changed() {
    // handle client joining/leaving while a game is in progress
}
```
The name is pretty self-explanatory, in this case for the minigame `CrazyCounting` we do not do anything if a player joins or leaves mid-game.

```C++
// crazycounting_mini_game.cpp
std::vector<Client *> CrazyCounting_MiniGame::getMinigameResult() {
    // sort players by count, submitted and time
    std::vector<CrazyCounting_Player*> sorted_players;
    for (auto& [_, player] : players) {
        sorted_players.push_back(&player);
    }
    std::sort(sorted_players.begin(), sorted_players.end());

    std::vector<Client*> result;
    for (CrazyCounting_Player* player: sorted_players) {
        result.push_back(game->get_clients()[player->client_id]);
    }

    return result;
}
```
The `getMinigameResult` function handles the scoring of the minigame when it is finished, it returns a list where the first player is the one that scored the highest in the minigame. From this the party leaderboard can be updated.

## Your custom send function to send information to the clients
Something that is not forced to implement in the miniGame class but is pretty vital, is your own send information function, this function creates a sendable flatbuffer message from your local gamestate or objects. this is an example of sending information in `CrazyCounting`:
```C++
// crazycounting_mini_game.cpp
void CrazyCounting_MiniGame::send_player_update(int client_id) {
    flatbuffers::FlatBufferBuilder builder;

    auto payload = CreateCrazyCountingPlayerUpdatePayload(builder, players[client_id].get_count(), remaining_time, players[client_id].submitted);

    auto miniGame = builder.CreateString("crazyCounting");
    
    auto gameStatePayload = CreateMiniGamePayloadType(builder, miniGame, GameStateType_CrazyCountingPlayerUpdate, 
                                                      GameStatePayload_CrazyCountingPlayerInputPayload, payload.Union());

    game->party->send_gamestate([client_id](Client* client) { return client->client_id == client_id; }, builder, gameStatePayload.Union());
}
```
To send information to the frontend every minigame needs to build its own `MiniGamePayload`, this is where you transform your local data/information about the game to a message sendable and usable for your frontend component. The `payload` in this example is one of the flatbuffer schemas and the `gameStatePayload` is the dynamically typed `MiniGamePayloadType`, because it is dynamically typed we need to provide what type it is when building the message. That why the function (automatically generated by flatbuffers) `CreateMiniGamePayloadType` takes the enum `GameStateType_CrazyCountingPlayerUpdate` and `GameStatePayload_CrazyCountingPlayerInputPayload` as parameters. The first one is for the enum and the second one is to set what type the payload is:
```
// MiniGamePayloadType.fbs
enum GameStateType: byte {
    CrazyCountingHostEntities,
    CrazyCountingPlayerInput,
    CrazyCountingPlayerUpdate,
}

union GameStatePayload {
    CrazyCountingHostEntitiesPayload,
    CrazyCountingPlayerInputPayload,
    CrazyCountingPlayerUpdatePayload,
}

table MiniGamePayloadType {
    minigame: string;
    gamestatetype: GameStateType;
    gamestatepayload: GameStatePayload;
}
```

## checklist for backend implementation of the minigame
- [ ] Created a new directory inside the `minigames` directory with its name the same as the name of your minigame.
- [ ] Every file for your minigame has the prefix: `{your_minigame_name}_`.
- [ ] Your base minigame file (`{your_minigame_name}_mini_game.h/c`) implements `MiniGame` and the necessary function.
- [ ] Custom send information function to send data to the frontend.  

> The examples are for the minigame `Crazy Counting` but they can be entirely customized to your liking, for example you can skip the results and finish the minigame right away. The only thing your minigame has to do is call `finished` sometimes so the next minigame can be played, the rest is all up to you!
</details>

---

# Vue frontend component
The goal for the frontend component is to display the gamestate and send playerinputs where necessary. Every minigame consists of a hostview and a playerview depending on the type of player. The `confettiStore.ts` sends the gamestate to the `gameManager.vue`, inside the gameManager the correct gamecomponent gets loaded dynamically without the need for switch cases. In other words, a new minigame only needs a frontend component to handle the hostview and playerview, and also to send any player input.

<details>
<summary>How to implement and examples</summary>

## Where to place the frontend components?
The directory structure for the frontend is almost the same as for the backend, only without the directory minigames. Minigame components are placed inside a directory with `{your_minigame_name}` inside the `components` directory. The name of the folder for your minigame should be in `camelCase` format. Inside this directory 2 files need to be present, one named `HostView.vue` and the other named `PlayerView.vue`. 

Because the components are dynamically loaded it is important to follow these naming rules, otherwise, the gamemanager cannot find the correct components to load in when trying to play the minigame. 

## Minigame viewState
The minigame will always be in one of these states: `Introduction`, `MiniGame` and `Results`. By saving these states in an enum you can let vue handle which HTML is being shown at what state:
```Typescript
// HostView.vue
enum ViewState {
  None,
  Introduction,
  MiniGame,
  Results
}

const viewState = ref<ViewState>(ViewState.None)
```
```HTML
// HostView.vue
<div v-if="viewState == ViewState.Introduction">
  <!-- The already existing introduction component -->
  <Introduction :data="intro" />
</div>
<div v-else-if="viewState == ViewState.MiniGame">
  <!-- your HTML code to show the minigame gameplay -->
</div>
<div v-else-if="viewState == ViewState.Results">
  <!-- your HTML code to show the results of the minigame -->
<div>
```
Inside the `update` function (example below), you can set the viewState according to which message you recieve.

## Implement the update method
Whenever new minigame data reaches the `gameManager`, it calls the update function inside the minigame component, that's why you need to implement this function so your frontend correctly resembles the gamestate. Just like the backend `process_input` function the `update` function takes in a parameter of the type `MiniGamePayloadType` and has a switch case to handle the input correctly:
```Typescript
// HostView.vue
const update = (data: MiniGamePayloadType) => {
  switch (data.gamestatetype()) {
    case GameStateType.CrazyCountingHostEntities: {
      viewState.value = ViewState.MiniGame
      const hostEntitiesPayload: CrazyCountingHostEntitiesPayload = data.gamestatepayload(new CrazyCountingHostEntitiesPayload())
      // Update the local data refs with the new data
    }
    case GameStateType.CrazyCountingResult: {
      viewState.value = ViewState.Results
      const resultsPayload: CrazyCountingResultPayload = data.gamestatepayload(new CrazyCountingResultPayload())
      // Update the local data refs with the new data
    }
    case GameStateType.MiniGameIntroduction: {
      viewState.value = ViewState.Introduction
      const introPayload: MiniGameIntroductionPayload = data.gamestatepayload(new MiniGameIntroductionPayload())
      // Update the local data refs with the new data
    }
  }
  return []
}

defineExpose({
  update
})
```
This is the update function for the `CrazyCounting` game for the HostView, we need a switch case because there are multiple gamestates inside a minigame. We only handle the one that is actually sent to us by the back-end, in the `PlayerView.vue` for example we only have to handle the `GameStateType.CrazyCountingPlayerUpdate`. After decoding the payload as the correct type you can update your local component refs to show the correct gamestate in your HTML.

## Implement custom send function
To handle player input you need to send messages to the backend, you need to build you own messages according to the flatbuffer schemas you made. Lets look at how `CrazyCounting` handles its playerinput where players can `increase`, `decrease` or `submit`:
```Typescript
// Generated Typescript file
export enum Input {
  Increase = 0,
  Decrease = 1,
  Submit = 2
}

// PlayerView.vue
const sendPlayerAction = (action: Input) => {
  let builder = new flatbuffers.Builder()

  let playerInput = CrazyCountingPlayerInputPayload.createCrazyCountingPlayerInputPayload(
    builder,
    action
  )

  let miniGame = builder.createString('crazyCounting');

  let miniGamePayload = MiniGamePayloadType.createMiniGamePayloadType(
    builder,
    miniGame,
    GameStateType.CrazyCountingPlayerInput,
    GameStatePayload.CrazyCountingPlayerInputPayload,
    playerInput
  )

  websocketStore.sendMessage(
    buildMessage(builder, miniGamePayload, MessageType.MiniGame, Payload.MiniGamePayloadType)
  )
}
```
When building the message we need to define what type the minigame payload is, that's why the enums `GameStateType.CrazyCountingPlayerInput` and `GameStatePayload.CrazyCountingPlayerInputPayload` are used to determine the type of the message just like the backend does. The `websocketStore.sendMessage()` function is called to send the message as a `miniGamePayload` to your backend.

## Checklist for frontend components
- [ ] Has a file named `HostView.vue` and `PlayerView.vue` inside the `{your_minigame_name}` directory.
- [ ] Your `{your_minigame_name}` directory is in `camelCase`.
- [ ] Implemented the `update` function inside the `HostView.vue` and `PlayerView.vue`.
- [ ] Implemented custom send_action function to send playeractions to your backend game logic.
> In your `update` function, handle only the cases that actually get send to the Host or Player, this is depended on what you are sending from your backend game loop in your minigame.
</details>

---

# Final remarks and tips
Building a minigame only takes 3 steps: create backend game logic, create flatbuffer schemas and create frontend components. They can all be made separately but it is generally nice to first think about your game logic what data you need to send to/from the backend from/to the frontend. Only after making the flatbuffer schema/generated files you can make the building/processing the messages for the frontend and backend. 

The [Confetti](C.O.N.F.E.T.T.I.) documentation contains more details about the flatbuffer schemas and how they are used in the project.

## troubleshoot tips
* In the frontend, do not reference the incoming data (flatbuffer generated types) directly, this is a big object with a lot of function to retrieve information and it does not work well with `Vue` or `Pixi.js`.
* If the message you build does not seem to reach the backend or frontend, double check your enums. Make sure while building the minigamePayload you provide the correct enum or type of the payload, otherwise while decoding the message it does not go in the correct switch case and you get little to no error for this. 
* When decoding the message does not seem to work, make sure you decode the payload with the correct `new {your_minigame}Payload` inside the function, otherwise the message does not get decoded well without throwing an error.