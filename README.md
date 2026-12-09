# Distributed E-Commerce Platform - Project Report

## 1. Project Overview
This project implements a distributed backend system for an e-commerce platform. It features an Event-Driven Architecture (EDA) using Spring Boot and Apache Kafka to ensure asynchronous processing and system decoupling.

## 2. System Architecture
- **Order Service (Producer)**: Exposes REST APIs and publishes order events to the Kafka topic `order-events`.
- **Inventory Service (Consumer)**: An independent listener that asynchronously consumes messages and processes inventory updates.
- **Frontend Demo Page**: A simple HTML page served by `/products/page` allowing users to test the system.
- **Message Broker**: Apache Kafka (running via Docker Compose on port 9092).
- **Database**: H2 in-memory database using Spring Data JPA.

## 3. Design Decisions and Justifications
- **Why Kafka?**: We used Kafka instead of synchronous HTTP calls to decouple the Order and Inventory services. This ensures that if the inventory service goes down, the order system remains operational, achieving "peak shaving".
- **Serialization**: Used `LongSerializer` and `StringSerializer` for strict type safety.

## 4. Challenges Faced and Solutions
- **Maven Dependency Errors**: Resolved structural issues in `pom.xml` by reorganizing dependencies inside the correct block.
- **YAML Configuration**: Fixed `DuplicateKeyException` by strictly enforcing YAML indentation rules.
- **Git Conflicts**: Used `git push -f` to synchronize the local working version with the remote repository.
- **Kafka Docker Connection**: Fixed AdminClient connection failures by adding KRaft environment variables to `compose.yaml`.

## 5. How to Run
1. Start Kafka: `docker compose up -d`
2. Run the app: Execute `EcommerceApplication.java`.
3. Open browser: `http://localhost:8080/products/page`
4. Click the "Buy iPhone" button and check the IDE console for Producer (`📤`) and Consumer (`📥`) logs.

## 6. Repository
[GitHub Repository Link](https://github.com/fanzhao6662026-dot/distributed-ecommerce)
