workspace {
    model {
        player = person "Player" "A person who joins a party on the route /join"
        host = person "Host" "A person who hosts a party on the route /host"
        docs = softwareSystem "Documentation" "Documentation for the People Party system" {
            !docs docs/home
            architecture = container "Architecture" "The architecture of the People Party system" "Markdown" {
                !docs docs/architecture
            }
        }

        peopleparty = softwareSystem "People Party" {
            frontend = container "Party Portal" "A web app for playing games with friends" "Vue.js" "Web Browser" {
                router = component "SPA View" "Render join or host route depending on the URI" "Vue Router" {
                    !docs docs/frontend/router
                }

                game_view = component "Interactive game view" "Display current active game component with game state" "Vue.js" {
                    !docs docs/frontend/game-view
                }

            }
            confetti = container "C.O.N.F.E.T.T.I." "A partygame framework adapter" "uWebsockets & Vue Pinia" {
                confetti_party = component "Confetti party manager" "Manages party events and keeps track of party members" "Frontend & Backend" {
                    !docs docs/confetti
                }


                confetti_socket = component "Confetti socket" "Manages socket communication between frontend & backend" "Frontend & Backend"{
                    !docs docs/confetti
                }
            }
            backend = container "Party Processor" "A backend for running party minigames" "c++" {
                game_manager = component "MiniGame manager" "Manages minigames" "c++" {
                    !docs docs/backend/game-manager
                }

                game = component "MiniGame" "A party game" "c++" {
                    !docs docs/backend/game
                }
            }
        }

        host -> router "/host"
        player -> router "/join"

        router -> game_view "Play game with Host or Player view"

        router -> confetti_party "Joining/Hosting a party"

        game_view -> confetti_socket "Player input"
        confetti_socket -> game_view "Game payload"

        confetti_party -> confetti_socket "Party events"
        confetti_socket -> game_manager "Player input"

        game -> confetti_socket "Game payload"

        game_manager -> game "Player input"

        // PlantUML Plugin
        !plugin plantuml.PlantUMLEncoderPlugin {
            "plantuml.url" "https://www.plantuml.com/plantuml"
        }
    }

    views {
        systemLandscape peopleparty "overview" {
            include peopleparty player host
            autoLayout
        }

        container peopleparty "peopleparty-overview" {
            include *
            autoLayout
        }

        component frontend "frontend-overview" {
            include *
        }

        component confetti "confetti-overview" {
            include *
        }

        component backend "backend-overview" {
            include *
            autoLayout
        }

        !include branding/styles.dsl
    }
}
