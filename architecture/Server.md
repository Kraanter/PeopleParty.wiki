# Architecture

![image](https://github.com/kraanter/peopleparty/wiki/assets/images/architecture-skylab-server.svg)

## Firewall

All incoming traffic is blocked by the PFSense firewall. Only the traffic on ports 80 and 443 is allowed to pass through to the reverse proxy.

## Reverse Proxy

The reverse proxy is a Nginx server that listens on ports 80 and 443. It forwards the incoming traffic to the appropriate server based on the domain name. This proxy is also where we change from https to http traffic. The only way to connect to the release and staging servers is through this reverse proxy.

## Staging

The staging server is a docker-compose server that runs the staging version of the application. It is only accessible through the reverse proxy. The staging server is used to test the application before it is released to the public and always reflects the staging branch of the GitHub repository.

## Release

The release server is a docker-compose server that runs the release version of the application. It is only accessible through the reverse proxy. The release server is the public version of the application and always reflects the latest release of the main branch of the GitHub repository.

