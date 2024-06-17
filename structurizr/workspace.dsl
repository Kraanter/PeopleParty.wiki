workspace {
    model {
        player = person "Player"
        host = person "Host"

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
                confetti_party = component "Confetti party manager" "Manages party events" "Frontend & Backend" {
                    !docs docs/confetti
                }


                confetti_socket = component "Confetti socket" "Manages socket communication between frontend & backend" "Frontend & Backend"{
                    !docs docs/confetti
                }
            }
            backend = container "Party Processor" "A backend for running party minigames" "c++" {
                game_manager = component "MiniGame manager" "Manages party games" "c++" {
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

        game_view -> confetti_socket "Send gameplay events"
        confetti_socket -> game_view "Send gamestate"

        confetti_party -> confetti_socket "Manages party events"
        confetti_socket -> game_manager "Manages incoming game events"

        game -> confetti_socket "Communicates confetti events"

        game_manager -> game "Manages party games"

        // PlantUML Plugin
        !plugin plantuml.PlantUMLEncoderPlugin {
            "plantuml.url" "http://localhost:9898/"
        }
    }

    views {
        systemLandscape peopleparty "overview" {
            include *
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
