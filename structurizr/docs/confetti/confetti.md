![](embed:confetti-overview)


C.O.N.F.E.T.T.I. (Concrete Object Notation For Efficient Transport Through Internet) is a custom communication framework that serves as the main communication between the gameserver (backend) and the playerview (frontend). It uses websockets and [Flatbuffers](https://flatbuffers.dev/) to frequently send the minimum amount of data to improve performance and updates per second for the minigames.

## Goal of confetti
The goal of confetti is to define a good structure for the communication between the frontend and the backend that also has fast serialisation and deserialization to minimize communication traffic. So it needs to connect the C++ backend with the typescript frontend as efficiently as possible.

## Structure
Confetti has two major tasks it needs to handle, it manages the websocket connection and the conversion from C++ objects to Typescript objects so the frontend playerview can correctly display the gamestate that resides in the backend gameserver. There are only a few things the gameserver has to send to the client; a state of the party so the client knows wich minigame is playing, a leaderboard to show the placement of each player and the gamestate of a minigame to actually show the minigame. The client only needs to send playerinput data, for example, button clicks or movement changes.

![confetti](https://github.com/Kraanter/PeopleParty/assets/70947553/33fc2177-70a3-486c-a331-c15dfa3eb316)

So confetti will contain all the details of the communication, the frontend or backend only have to call functions from confetti to send objects or listen for events to update the state. By encapsulating the websockets inside confetti the frontend or backend do not have to worry about any communication, you just have to call a function from confetti if you want to send or receive data.

To send the data over the websocket a small conversion from an int8 array to string is needed because the [UWebsocket](https://github.com/uNetworking/uWebSockets) C++ interpretation expects strings as websocket message.
```c++
std::string dataAsString = std::string(reinterpret_cast<const char*>(payload), size);
const uint8_t *dataAsUint8 = reinterpret_cast<const uint8_t *>(message.data());
```
```ts
// it does not need encoding, only string to Uint8Array:
var enc = new TextEncoder()
let data = enc.encode(event.data)
```

![confettiTransformation](https://github.com/Kraanter/PeopleParty/assets/70947553/3f3e1c52-daa9-4f7f-a308-4aec91e831f2)

## Flatbuffers
[Flatbuffers](https://flatbuffers.dev/) is used to quickly convert objects to binary and back to reduce the number of bytes that needs to be sent over the internet through the websockets.

### Why Flatbuffers?
Flatbuffers is a very [fast](https://flatbuffers.dev/flatbuffers_benchmarks.html) cross-platform serialization and deserialization library for C++, typescript and more. By converting objects to binary it is one of the most efficient methods to send the least amount of data, compared to JSON which is way bigger and takes longer to serialize and deserialize. Perfect for our use case of sending gamedata 30-60 times a second!

### Flatbuffer schemas
To implement flatbuffers you need to start with a schema, this is the blueprint of your object(s) that you want to use in multiple languages. For example:
```fbs
enum MessageType: byte {
    Host,
    Join,
}

union Payload {
    HostPayloadType,
    JoinPayloadType,
}

table Message {
    type: MessageType;
    payload: Payload;
}

root_type Message;
```
In this project we are using type dependent properties, this is because the `payload` of the option is a different type depending on the message `type`. The `union` keyword is used to specify that the `payload` property can have one of these values. For example if the message is of type `Host` it will have the class `HostPayloadType` as payload:
```fbs
table HostPayloadType {
    room_id: long;
}

root_type HostPayloadType;
```

### building the C++/ts files
Flatbuffers uses a [schema compiler](https://flatbuffers.dev/flatbuffers_guide_using_schema_compiler.html) to generate object files for almost every language. For this project we only need C++ and typescript.
```sh
flatc --cpp --ts -o fbsout/ schemes/messageClass.fbs --gen-all
```
the `--cpp` and `--ts` describe for wich languages we want to generate files, the `messageClass.fbs` is your schema file and `--gen-all` is useful because it will also generate the files the main fbs includes.

### Serialize and Deserialize
After using the schema compiler the C++ and typescript files objects can be converted to binary using the builders from the generated files. To build the object you set the properties of the object and combine it to make the final message. `MessageType_` and `Payload_` are enums to define the type of the message and the type of the payload.
```c++
flatbuffers::FlatBufferBuilder builder;

auto payload = CreateHostPayloadType(builder, room_id);
auto message = CreateMessage(builder, MessageType_Host, Payload_HostPayloadType, payload.Union());

builder.Finish(message);

uint8_t *buf = builder.GetBufferPointer();
```
Deserializing is almost the same, depending on the type of the message the correct typescript payload interface is used to convert the object.
```ts
const buf = new flatbuffers.ByteBuffer(data: Uint8Array);
const receivedMessage = Message.getRootAsMessage(buf);

switch (receivedMessage.type()) {
    case MessageType.Host: {
        const hostPayload = receivedMessage.payload(new HostPayloadType());
        break;
    }
    case MessageType.Join: {
        const joinPayload = receivedMessage.payload(new JoinPayloadType());
        break;
    }
}
```

## Prototype
In the branch `expirimental/test-websockets` is a prototype of using Flatbuffers over websockets to send and receive data. This prototype also makes use of a shell script to automatically generate schema files that makes it more modular. If a payloadType schema is put in one of the folders inside `/schemes`, it will get added as a message type (see `messageClass.fbs`).

A few commands are included in the package.json to automate the generation of the messageClass.fbs file and the C++/ts files (windows commands):
```json
"flatbuffers:all": "npm run build:flatbuffer  && npm run move:flatbuffer",

"build:flatbuffer": "bash schemes/builder.sh && flatc --cpp --ts -o fbsout/ schemes/messageClass.fbs --gen-all",
"move:flatbuffer": "move fbsout\\messageClass_generated.h backend\\src\\flatbuffer\\ && move fbsout\\*.ts frontend\\src\\flatbuffers\\",
```

The prototype showcases how the implementation of confetti can be done. This gives a good basis for the application and how we want to efficiently connect the frontend playerview with the backend gameserver.

## Resources
- [UWebSockets](https://github.com/uNetworking/uWebSockets)
- [Websockets](https://developer.mozilla.org/en-US/docs/Web/API/WebSocket)
- [Flatbuffers](https://flatbuffers.dev/)
- [Flatbuffers Github](https://github.com/google/flatbuffers)
- [Flatbuffers schema compiler](https://github.com/google/flatbuffers/releases)
- [Comparison between different serializers/deserializers](https://github.com/thekvs/cpp-serializers)
