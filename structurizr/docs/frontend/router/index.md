![](embed:frontend-overview)

## User agent based routing

The user agent based routing is a routing mechanism that allows the server to serve different content based on the user agent. This is used on the root path `/` to redirect the user to the appropriate page.

If the user is on a mobile device, they are redirected to the `join` page. If the user is on a desktop device, they are redirected to the `host` page. This is done to provide the best user experience for each device type.


## Join page

The join page has a query parameter `code` that is used to transfer the game code from the host to the player when scanning a QR-code.
