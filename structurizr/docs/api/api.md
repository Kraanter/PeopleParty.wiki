# API
A API diagram.
![](embed:backend-overview)

```plantuml
@startuml api
package "API" {
  [API Gateway]
  [API Service]
  [API Database]
}

[API Gateway] --> [API Service] : HTTP
[API Service] --> [API Database] : JDBC
@enduml
```
# API Gateway

The API Gateway is the entry point for all incoming requests. It is responsible for routing requests to the appropriate service and handling authentication and authorization.
