# ShopStream ? Distributed E-Commerce Platform

## Services
- product-service (8081): product CRUD, Redis cache for GET /products/{id}, Kafka product-events and inventory-events
- order-service (8082): order creation and async confirmation via Kafka
- notification-service: consumes order-events and inventory-events and logs emails
- search-service (8084): Elasticsearch index kept in sync through Kafka product-events
- cart-service (8085): Redis shopping carts, checkout to order-service

## Cart expiration
Shopping carts are stored in Redis under `@RedisHash("carts")` and expire after **3600 seconds (1 hour)** using `@TimeToLive`.
