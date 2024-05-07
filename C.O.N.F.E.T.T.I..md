C.O.N.F.E.T.T.I. (Concrete Object Notation For Efficient Transport Through Internet) is a custom communication framework that serves as the main communication between the gameserver and the playerview. It uses websockets and [Flatbuffers](https://flatbuffers.dev/) to frequently send the minimum amount of data to improve performance and updates per second for the minigames.


## Structure
Confetti connects the gameserver and the playerview, its main goal is to provide a good framework so the c++ backend server can communicate with the typescript frontend client.

![confetti](https://github.com/Kraanter/PeopleParty/assets/70947553/fa9163fd-8769-448b-8abe-dc2531438b49)

Confetti will contain all the details of the communication, the frontend or backend only have to call functions from confetti to send objects or listen for events to update the state. By encapsulating the websockets inside confetti the frontend or backend do not have to worry about any communication, you just have to call a function from confetti if you want to send or receive data.

## Flatbuffers
[Flatbuffers](https://flatbuffers.dev/) is used to quickly convert objects to binary and back to reduce the number of bytes that needs to be sent over the internet through the websockets.

### Why Flatbuffers?
Flatbuffers is a very [fast](https://flatbuffers.dev/flatbuffers_benchmarks.html) cross-platform serialization and deserialization library for C++, typescript and more. By converting objects to binary it is one of the most efficient methods to send the least amount of data, compared to JSON which is way bigger and takes longer to serialize and deserialize. Perfect for our use case of sending gamedata 30-60 times a second!

### Flatbuffer schemes
To implement flatbuffers you need to start with a scheme, this is the blueprint of your object(s) that you want to use in multiple languages. For example:
```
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
```
table HostPayloadType {
    room_id: long;
}

root_type HostPayloadType;
```

### Serialize and Deserialize
After using the [schema compiler](https://flatbuffers.dev/flatbuffers_guide_using_schema_compiler.html) it will generate C++ and Typescript files with builders included to convert the object into an int8 byte array: 
```
flatbuffers::FlatBufferBuilder builder;

auto payload = CreateHostPayloadType(builder, room_id);
auto message = CreateMessage(builder, MessageType_Host, Payload_HostPayloadType, payload.Union());

builder.Finish(message);

uint8_t *buf = builder.GetBufferPointer();
```
-more about the deserializing