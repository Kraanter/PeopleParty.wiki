# C.O.N.F.E.T.T.I.
C.O.N.F.E.T.T.I. (Concrete Object Notation For Efficient Transport Through Internet) is a custom communication framework that serves as the main communication between the gameserver and the playerview. It uses websockets and [Flatbuffers](https://flatbuffers.dev/) to frequently send the minimum amount of data to improve performance and updates per second for the minigames.


## Structure
Confetti connects the gameserver and the playerview, its main goal is to provide a good framework so the c++ backend server can communicate with the typescript frontend client.

![confetti](https://github.com/Kraanter/PeopleParty/assets/70947553/fa9163fd-8769-448b-8abe-dc2531438b49)

Confetti will contain all the details of the communication, the frontend or backend only have to call functions from confetti to send objects or listen for events to update the state.

## Flatbuffers
[Flatbuffers](https://flatbuffers.dev/) are used to quickly convert objects to binary and back to reduce the number of bytes that need to be sent over the internet through the websockets. More information on how we implemented the flatbuffers.
