workspace {
    model {
        player = person "Player"
        host = person "Host"

        peopleparty = softwareSystem "People Party" {
            frontend = container "Party Portal" "A web app for playing games with friends" "Vue.js" "Web Browser" {
                host_view = component "Host Page" {
                    !docs docs/frontend/host-view
                }

                join_view = component "Join Page" {
                    !docs docs/frontend/join-view
                }

                game_view = component "Interactive game view" {
                    !docs docs/frontend/game-view
                }

                group "C.O.N.F.E.T.T.I." {
                    confetti_front = component "Confetti party manager" {
                        !docs docs/confetti
                    }

                    confetti_game = component "Confetti game manager" {
                        !docs docs/confetti
                    }

                    socket = component "Confetti socket" {
                        !docs docs/confetti
                    }
                }
            }
            backend = container "Party Processor" {
                game = component "Game" {
                    !docs docs/backend/game
                }

                group "C.O.N.F.E.T.T.I." {
                    party_manager = component "Party Manager" {
                        !docs docs/confetti
                    }

                    game_manager = component "Game Manager" {
                        !docs docs/confetti
                    }

                    microsocket = component "Confetti socket" {
                        !docs docs/confetti
                    }
                }

            }
        }

        host -> host_view "/host"
        player -> join_view "/join"

        join_view -> game_view "Play"
        host_view -> game_view "View"

        join_view -> confetti_front "Joining a party"
        host_view -> confetti_front "Hosting a party"

        game_view -> confetti_game "Send gameplay events"
        confetti_game -> game_view "Send gamestate"

        confetti_front -> socket "Manages party events"
        confetti_game -> socket "Manages gameplay events"

        socket -> microsocket "Communicates confetti events"

        microsocket -> party_manager "Manages party events"
        microsocket -> game_manager "Manages game events"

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
            autoLayout
        }

        component backend "backend-overview" {
            include *
            autoLayout
        }

        # component webserver "webserver-overview" {
        #     include *
        #     autoLayout
        # }

        # container backend "backend-overview" {
        #     include *
        #     autoLayout
        # }

        !include branding/styles.dsl
    }
}
