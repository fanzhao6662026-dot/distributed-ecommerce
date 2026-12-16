# ShopStream – Distributed E-Commerce Platform

## Architecture

ShopStream is a distributed e-commerce platform built from Spring Boot microservices:

- **discovery-server** (8761): Eureka service discovery (`@EnableEurekaServer`)
- **config-server** (8888): centralized configuration backed by `config-repo` (`@EnableConfigServer`)
- **api-gateway** (8080, the only published host port): Spring Cloud Gateway, routes `/api/products/**`, `/api/orders/**`, `/api/carts/**`, `/api/search/**` to `lb://` services with `StripPrefix=1`, plus global `RequestIdFilter` setting/logging `X-Request-Id`
- **product-service** (8081, scaled to 2 instances): product CRUD, Redis cache, Kafka `product-events` and `inventory-events`
- **order-service** (8082): order creation and async status via Kafka, Feign client to `product-service`
- **cart-service** (8085): Redis shopping carts, checkout via Feign client to `order-service`
- **search-service** (8084): Elasticsearch catalog index, consumes `product-events`
- **notification-service** (8083): consumes `order-events` and `inventory-events`, logs EMAIL for final order status
- Infrastructure: Kafka (KRaft, 1 broker), Elasticsearch 8.12 single-node, Redis 7 with password, MySQL 8 x2

Each service owns its own data and never reads another service's database. Services communicate via REST (Feign) or Kafka events.

## Run

```bash
docker compose up -d --build --scale product-service=2