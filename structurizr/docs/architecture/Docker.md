## Docker Compose

```plantuml
@startuml architecture-Docker-compose
package "Docker Compose" #lightyellow {
  node PeoplePartyProxy as proxy #lightblue
  node PeoplePartyProcessor as processor #lightblue
  node PeoplePartyPortal as portal #lightblue
}

proxy --> portal : all other traffic
proxy --> processor : All traffic for /confetti

@enduml
```

The `docker-compose.yml` file is used to deploy the People Party application as a whole. It contains the configuration for the frontend and backend services as well as a reverse proxy to route between the two.

### Reverse Proxy (PeoplePartyProxy)

The reverse proxy service is built form the NGINX docker image, the configuration for this image can be found in the `nginx` directory. This is an NGINX server that routes traffic between the frontend and backend services. This image is built on the server through the GitHub workflow.

### Frontend (PeoplePartyPortal)

The frontend service is built from the `frontend` directory. This is a Vue application that is served by an NGINX server. The NGINX server is configured to serve the frontend application on port 80. This image is built in a GitHub workflow and is named PeoplePartyPortal.

### Backend (PeoplePartyProcessor)

The backend service is built from the `backend` directory. This is a C++ web-socket server that runs standalone. This image is built in a GitHub workflow and is named PeoplePartyProcessor.
