function Write-TextFile($path, $content) {
    $dir = Split-Path -Parent $path
    if ($dir -and !(Test-Path $dir)) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
    }
    Set-Content -Path $path -Value $content -Encoding ascii
}

# ================= discovery-server =================
Write-TextFile "discovery-server/pom.xml" @'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.5</version>
        <relativePath/>
    </parent>
    <groupId>com.shopstream</groupId>
    <artifactId>discovery-server</artifactId>
    <version>1.0.0</version>
    <name>discovery-server</name>
    <properties>
        <java.version>17</java.version>
        <spring-cloud.version>2023.0.1</spring-cloud.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-netflix-eureka-server</artifactId>
        </dependency>
    </dependencies>
    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
'@

Write-TextFile "discovery-server/Dockerfile" @'
FROM maven:3.9.6-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src ./src
RUN mvn clean package -DskipTests

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /app/target/discovery-server-1.0.0.jar app.jar
EXPOSE 8761
ENTRYPOINT ["java", "-jar", "app.jar"]
'@

Write-TextFile "discovery-server/src/main/resources/application.yml" @'
server:
  port: 8761

spring:
  application:
    name: discovery-server

eureka:
  client:
    register-with-eureka: false
    fetch-registry: false
'@

Write-TextFile "discovery-server/src/main/java/com/shopstream/discovery/DiscoveryServerApplication.java" @'
package com.shopstream.discovery;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.netflix.eureka.server.EnableEurekaServer;

@SpringBootApplication
@EnableEurekaServer
public class DiscoveryServerApplication {
    public static void main(String[] args) {
        SpringApplication.run(DiscoveryServerApplication.class, args);
    }
}
'@

# ================= config-server =================
Write-TextFile "config-server/pom.xml" @'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.5</version>
        <relativePath/>
    </parent>
    <groupId>com.shopstream</groupId>
    <artifactId>config-server</artifactId>
    <version>1.0.0</version>
    <name>config-server</name>
    <properties>
        <java.version>17</java.version>
        <spring-cloud.version>2023.0.1</spring-cloud.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-config-server</artifactId>
        </dependency>
    </dependencies>
    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
'@

Write-TextFile "config-server/Dockerfile" @'
FROM maven:3.9.6-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src ./src
RUN mvn clean package -DskipTests

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /app/target/config-server-1.0.0.jar app.jar
EXPOSE 8888
ENTRYPOINT ["java", "-jar", "app.jar"]
'@

Write-TextFile "config-server/src/main/resources/application.yml" @'
server:
  port: 8888

spring:
  application:
    name: config-server
  profiles:
    active: native
  cloud:
    config:
      server:
        native:
          search-locations: file:/config-repo
'@

Write-TextFile "config-server/src/main/java/com/shopstream/config/ConfigServerApplication.java" @'
package com.shopstream.config;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.config.server.EnableConfigServer;

@SpringBootApplication
@EnableConfigServer
public class ConfigServerApplication {
    public static void main(String[] args) {
        SpringApplication.run(ConfigServerApplication.class, args);
    }
}
'@

# ================= config-repo =================
Write-TextFile "config-repo/application.yml" @'
eureka:
  client:
    service-url:
      defaultZone: http://discovery-server:8761/eureka/
  instance:
    prefer-ip-address: true

spring:
  kafka:
    bootstrap-servers: kafka:29092
    producer:
      key-serializer: org.apache.kafka.common.serialization.StringSerializer
      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer
    consumer:
      auto-offset-reset: earliest
      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
      value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer
      properties:
        spring.json.trusted.packages: "*"
        spring.json.use.type.headers: false
  data:
    redis:
      host: redis
      port: 6379
      password: redispass
  elasticsearch:
    uris: http://elasticsearch:9200

app:
  topics:
    order-events: order-events
    inventory-events: inventory-events
    product-events: product-events
'@

Write-TextFile "config-repo/product-service.yml" @'
server:
  port: 8081

spring:
  datasource:
    url: jdbc:mysql://mysql-product:3306/product_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
    username: product_user
    password: product_pass
    driver-class-name: com.mysql.cj.jdbc.Driver
  jpa:
    hibernate:
      ddl-auto: update
    open-in-view: false
  cache:
    type: redis
  kafka:
    consumer:
      group-id: product-service
      properties:
        spring.json.value.default.type: com.shopstream.product.event.OrderEvent
'@

Write-TextFile "config-repo/order-service.yml" @'
server:
  port: 8082

spring:
  datasource:
    url: jdbc:mysql://mysql-order:3306/order_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
    username: order_user
    password: order_pass
    driver-class-name: com.mysql.cj.jdbc.Driver
  jpa:
    hibernate:
      ddl-auto: update
    open-in-view: false
  kafka:
    consumer:
      group-id: order-service
      properties:
        spring.json.value.default.type: com.shopstream.order.event.InventoryEvent
'@

Write-TextFile "config-repo/cart-service.yml" @'
server:
  port: 8085
'@

Write-TextFile "config-repo/search-service.yml" @'
server:
  port: 8084

spring:
  kafka:
    consumer:
      group-id: search-service
      properties:
        spring.json.value.default.type: com.shopstream.search.event.ProductEvent
'@

Write-TextFile "config-repo/notification-service.yml" @'
server:
  port: 8083

spring:
  main:
    web-application-type: none
  kafka:
    consumer:
      group-id: notification-service
'@

Write-TextFile "config-repo/api-gateway.yml" @'
server:
  port: 8080

spring:
  cloud:
    gateway:
      routes:
        - id: product-service
          uri: lb://product-service
          predicates:
            - Path=/api/products/**
          filters:
            - StripPrefix=1
        - id: order-service
          uri: lb://order-service
          predicates:
            - Path=/api/orders/**
          filters:
            - StripPrefix=1
        - id: cart-service
          uri: lb://cart-service
          predicates:
            - Path=/api/carts/**
          filters:
            - StripPrefix=1
        - id: search-service
          uri: lb://search-service
          predicates:
            - Path=/api/search/**
          filters:
            - StripPrefix=1
'@

# ================= api-gateway =================
Write-TextFile "api-gateway/pom.xml" @'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.5</version>
        <relativePath/>
    </parent>
    <groupId>com.shopstream</groupId>
    <artifactId>api-gateway</artifactId>
    <version>1.0.0</version>
    <name>api-gateway</name>
    <properties>
        <java.version>17</java.version>
        <spring-cloud.version>2023.0.1</spring-cloud.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-gateway</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-netflix-eureka-client</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-config</artifactId>
        </dependency>
    </dependencies>
    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
'@

Write-TextFile "api-gateway/Dockerfile" @'
FROM maven:3.9.6-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src ./src
RUN mvn clean package -DskipTests

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /app/target/api-gateway-1.0.0.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
'@

Write-TextFile "api-gateway/src/main/resources/application.yml" @'
spring:
  application:
    name: api-gateway
  config:
    import: optional:configserver:http://config-server:8888
'@

Write-TextFile "api-gateway/src/main/java/com/shopstream/gateway/ApiGatewayApplication.java" @'
package com.shopstream.gateway;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;

@SpringBootApplication
@EnableDiscoveryClient
public class ApiGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(ApiGatewayApplication.class, args);
    }
}
'@

Write-TextFile "api-gateway/src/main/java/com/shopstream/gateway/filter/RequestIdFilter.java" @'
package com.shopstream.gateway.filter;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.util.UUID;

@Component
public class RequestIdFilter implements GlobalFilter, Ordered {

    private static final Logger log = LoggerFactory.getLogger(RequestIdFilter.class);

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        String requestId = exchange.getRequest().getHeaders().getFirst("X-Request-Id");
        if (requestId == null || requestId.isBlank()) {
            requestId = UUID.randomUUID().toString();
        }

        ServerHttpRequest mutated = exchange.getRequest().mutate()
                .header("X-Request-Id", requestId)
                .build();

        log.info("X-Request-Id={} path={}", requestId, exchange.getRequest().getURI().getPath());
        exchange.getResponse().getHeaders().add("X-Request-Id", requestId);

        return chain.filter(exchange.mutate().request(mutated).build());
    }

    @Override
    public int getOrder() {
        return Ordered.HIGHEST_PRECEDENCE;
    }
}
'@

# ================= product-service =================
Write-TextFile "product-service/pom.xml" @'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.5</version>
        <relativePath/>
    </parent>
    <groupId>com.shopstream</groupId>
    <artifactId>product-service</artifactId>
    <version>1.0.0</version>
    <name>product-service</name>
    <properties>
        <java.version>17</java.version>
        <spring-cloud.version>2023.0.1</spring-cloud.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-redis</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-cache</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.kafka</groupId>
            <artifactId>spring-kafka</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-netflix-eureka-client</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-config</artifactId>
        </dependency>
        <dependency>
            <groupId>com.mysql</groupId>
            <artifactId>mysql-connector-j</artifactId>
            <scope>runtime</scope>
        </dependency>
    </dependencies>
    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
'@

Write-TextFile "product-service/src/main/resources/application.yml" @'
spring:
  application:
    name: product-service
  config:
    import: optional:configserver:http://config-server:8888
'@

Write-TextFile "product-service/src/main/java/com/shopstream/product/ProductServiceApplication.java" @'
package com.shopstream.product;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;

@SpringBootApplication
@EnableCaching
@EnableDiscoveryClient
public class ProductServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(ProductServiceApplication.class, args);
    }
}
'@

Write-TextFile "product-service/src/main/java/com/shopstream/product/config/RequestIdFilter.java" @'
package com.shopstream.product.config;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

@Component
public class RequestIdFilter extends OncePerRequestFilter {
    private static final Logger log = LoggerFactory.getLogger(RequestIdFilter.class);

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        String requestId = request.getHeader("X-Request-Id");
        if (requestId == null || requestId.isBlank()) {
            requestId = "none";
        }
        log.info("X-Request-Id={} {} {}", requestId, request.getMethod(), request.getRequestURI());
        response.setHeader("X-Request-Id", requestId);
        filterChain.doFilter(request, response);
    }
}
'@

Write-TextFile "product-service/src/main/java/com/shopstream/product/listener/OrderEventListener.java" @'
package com.shopstream.product.listener;

import com.shopstream.product.event.OrderEvent;
import com.shopstream.product.service.InventoryService;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
public class OrderEventListener {

    private final InventoryService inventoryService;

    public OrderEventListener(InventoryService inventoryService) {
        this.inventoryService = inventoryService;
    }

    @KafkaListener(topics = "${app.topics.order-events}", groupId = "product-service")
    public void onOrderEvent(OrderEvent event) {
        inventoryService.handleOrderEvent(event);
    }
}
'@

Write-TextFile "product-service/src/main/java/com/shopstream/product/service/InventoryService.java" @'
package com.shopstream.product.service;

import com.shopstream.product.entity.ProcessedOrder;
import com.shopstream.product.entity.Product;
import com.shopstream.product.event.InventoryEvent;
import com.shopstream.product.event.OrderEvent;
import com.shopstream.product.repository.ProcessedOrderRepository;
import com.shopstream.product.repository.ProductRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.cache.Cache;
import org.springframework.cache.CacheManager;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;

@Service
public class InventoryService {

    private final ProductRepository productRepository;
    private final ProcessedOrderRepository processedOrderRepository;
    private final KafkaTemplate<String, Object> kafkaTemplate;
    private final CacheManager cacheManager;

    @Value("${app.topics.inventory-events:inventory-events}")
    private String inventoryEventsTopic;

    public InventoryService(ProductRepository productRepository,
                            ProcessedOrderRepository processedOrderRepository,
                            KafkaTemplate<String, Object> kafkaTemplate,
                            CacheManager cacheManager) {
        this.productRepository = productRepository;
        this.processedOrderRepository = processedOrderRepository;
        this.kafkaTemplate = kafkaTemplate;
        this.cacheManager = cacheManager;
    }

    @Transactional
    public void handleOrderEvent(OrderEvent event) {
        if (event == null || !"OrderPlaced".equals(event.getEventType()) || event.getOrderId() == null) {
            return;
        }

        Long orderId = event.getOrderId();
        if (processedOrderRepository.existsById(orderId)) {
            return;
        }

        boolean enough = true;
        List<Product> products = new ArrayList<>();

        if (event.getItems() == null || event.getItems().isEmpty()) {
            enough = false;
        } else {
            for (OrderEvent.OrderItemDto item : event.getItems()) {
                Product product = productRepository.findById(item.getProductId()).orElse(null);
                if (product == null || product.getStock() == null || product.getStock() < item.getQuantity()) {
                    enough = false;
                    break;
                }
                products.add(product);
            }
        }

        InventoryEvent out = new InventoryEvent();
        out.setOrderId(orderId);

        if (enough) {
            Cache cache = cacheManager.getCache("products");
            for (int i = 0; i < products.size(); i++) {
                Product product = products.get(i);
                product.setStock(product.getStock() - event.getItems().get(i).getQuantity());
                productRepository.save(product);
                if (cache != null) {
                    cache.evict(product.getId());
                }
            }
            processedOrderRepository.save(new ProcessedOrder(orderId, "StockReserved"));
            out.setEventType("StockReserved");
        } else {
            processedOrderRepository.save(new ProcessedOrder(orderId, "StockRejected"));
            out.setEventType("StockRejected");
            out.setReason("Insufficient stock or unknown product");
        }

        kafkaTemplate.send(inventoryEventsTopic, String.valueOf(orderId), out);
    }
}
'@

# ================= order-service =================
Write-TextFile "order-service/pom.xml" @'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.5</version>
        <relativePath/>
    </parent>
    <groupId>com.shopstream</groupId>
    <artifactId>order-service</artifactId>
    <version>1.0.0</version>
    <name>order-service</name>
    <properties>
        <java.version>17</java.version>
        <spring-cloud.version>2023.0.1</spring-cloud.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.kafka</groupId>
            <artifactId>spring-kafka</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-netflix-eureka-client</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-config</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-openfeign</artifactId>
        </dependency>
        <dependency>
            <groupId>com.mysql</groupId>
            <artifactId>mysql-connector-j</artifactId>
            <scope>runtime</scope>
        </dependency>
    </dependencies>
    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
'@

Write-TextFile "order-service/src/main/resources/application.yml" @'
spring:
  application:
    name: order-service
  config:
    import: optional:configserver:http://config-server:8888
'@

Write-TextFile "order-service/src/main/java/com/shopstream/order/OrderServiceApplication.java" @'
package com.shopstream.order;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.cloud.openfeign.EnableFeignClients;

@SpringBootApplication
@EnableDiscoveryClient
@EnableFeignClients
public class OrderServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(OrderServiceApplication.class, args);
    }
}
'@

Write-TextFile "order-service/src/main/java/com/shopstream/order/client/ProductClient.java" @'
package com.shopstream.order.client;

import com.shopstream.order.controller.ProductDto;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

@FeignClient(name = "product-service")
public interface ProductClient {

    @GetMapping("/products/{id}")
    ProductDto getProduct(@PathVariable("id") Long id);
}
'@

Write-TextFile "order-service/src/main/java/com/shopstream/order/config/RequestIdFilter.java" @'
package com.shopstream.order.config;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

@Component
public class RequestIdFilter extends OncePerRequestFilter {
    private static final Logger log = LoggerFactory.getLogger(RequestIdFilter.class);

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        String requestId = request.getHeader("X-Request-Id");
        if (requestId == null || requestId.isBlank()) {
            requestId = "none";
        }
        log.info("X-Request-Id={} {} {}", requestId, request.getMethod(), request.getRequestURI());
        response.setHeader("X-Request-Id", requestId);
        filterChain.doFilter(request, response);
    }
}
'@

Write-TextFile "order-service/src/main/java/com/shopstream/order/listener/InventoryListener.java" @'
package com.shopstream.order.listener;

import com.shopstream.order.event.InventoryEvent;
import com.shopstream.order.service.OrderService;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
public class InventoryListener {

    private final OrderService orderService;

    public InventoryListener(OrderService orderService) {
        this.orderService = orderService;
    }

    @KafkaListener(topics = "${app.topics.inventory-events}", groupId = "order-service")
    public void onInventoryEvent(InventoryEvent event) {
        orderService.handleInventoryEvent(event);
    }
}
'@

Write-TextFile "order-service/src/main/java/com/shopstream/order/service/OrderService.java" @'
package com.shopstream.order.service;

import com.shopstream.order.client.ProductClient;
import com.shopstream.order.controller.CreateOrderRequest;
import com.shopstream.order.controller.ProductDto;
import com.shopstream.order.entity.Order;
import com.shopstream.order.entity.OrderItem;
import com.shopstream.order.event.InventoryEvent;
import com.shopstream.order.event.OrderEvent;
import com.shopstream.order.repository.OrderRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class OrderService {

    private final OrderRepository repository;
    private final ProductClient productClient;
    private final KafkaTemplate<String, Object> kafkaTemplate;

    @Value("${app.topics.order-events:order-events}")
    private String orderEventsTopic;

    public OrderService(OrderRepository repository,
                        ProductClient productClient,
                        KafkaTemplate<String, Object> kafkaTemplate) {
        this.repository = repository;
        this.productClient = productClient;
        this.kafkaTemplate = kafkaTemplate;
    }

    public Order createOrder(CreateOrderRequest request) {
        Order order = new Order();
        double total = 0.0;

        for (CreateOrderRequest.ItemRequest itemReq : request.getItems()) {
            ProductDto product = productClient.getProduct(itemReq.getProductId());

            if (product == null || product.getPrice() == null) {
                throw new RuntimeException("Product not found: " + itemReq.getProductId());
            }

            OrderItem item = new OrderItem();
            item.setProductId(product.getId());
            item.setQuantity(itemReq.getQuantity());
            item.setUnitPrice(product.getPrice());
            item.setSubtotal(product.getPrice() * itemReq.getQuantity());
            total += item.getSubtotal();

            order.addItem(item);
        }

        order.setTotalPrice(total);
        order.setStatus(Order.Status.PENDING);

        Order saved = repository.save(order);

        List<OrderEvent.OrderItemDto> items = saved.getItems().stream().map(i -> {
            OrderEvent.OrderItemDto dto = new OrderEvent.OrderItemDto();
            dto.setProductId(i.getProductId());
            dto.setQuantity(i.getQuantity());
            return dto;
        }).collect(Collectors.toList());

        OrderEvent event = OrderEvent.placed(saved.getId(), items);
        kafkaTemplate.send(orderEventsTopic, String.valueOf(saved.getId()), event);

        return saved;
    }

    public Order getOrder(Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new RuntimeException("Order not found: " + id));
    }

    public void handleInventoryEvent(InventoryEvent event) {
        if (event == null || event.getOrderId() == null) {
            return;
        }

        Order order = getOrder(event.getOrderId());
        if (order.getStatus() != Order.Status.PENDING) {
            return;
        }

        if ("StockReserved".equals(event.getEventType())) {
            order.setStatus(Order.Status.CONFIRMED);
            repository.save(order);
            publishStatusEvent(order.getId(), "OrderConfirmed");
        } else if ("StockRejected".equals(event.getEventType())) {
            order.setStatus(Order.Status.REJECTED);
            repository.save(order);
            publishStatusEvent(order.getId(), "OrderRejected");
        }
    }

    private void publishStatusEvent(Long orderId, String eventType) {
        OrderEvent event = new OrderEvent();
        event.setEventType(eventType);
        event.setOrderId(orderId);
        kafkaTemplate.send(orderEventsTopic, String.valueOf(orderId), event);
    }
}
'@

# ================= cart-service =================
Write-TextFile "cart-service/pom.xml" @'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.5</version>
        <relativePath/>
    </parent>
    <groupId>com.shopstream</groupId>
    <artifactId>cart-service</artifactId>
    <version>1.0.0</version>
    <name>cart-service</name>
    <properties>
        <java.version>17</java.version>
        <spring-cloud.version>2023.0.1</spring-cloud.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-redis</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-netflix-eureka-client</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-config</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-openfeign</artifactId>
        </dependency>
    </dependencies>
    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
'@

Write-TextFile "cart-service/src/main/resources/application.yml" @'
spring:
  application:
    name: cart-service
  config:
    import: optional:configserver:http://config-server:8888
'@

Write-TextFile "cart-service/src/main/java/com/shopstream/cart/CartServiceApplication.java" @'
package com.shopstream.cart;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.cloud.openfeign.EnableFeignClients;

@SpringBootApplication
@EnableDiscoveryClient
@EnableFeignClients
public class CartServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(CartServiceApplication.class, args);
    }
}
'@

Write-TextFile "cart-service/src/main/java/com/shopstream/cart/client/OrderClient.java" @'
package com.shopstream.cart.client;

import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;

import java.util.Map;

@FeignClient(name = "order-service")
public interface OrderClient {

    @PostMapping("/orders")
    Map<String, Object> createOrder(@RequestBody Map<String, Object> request);

    @GetMapping("/orders/{id}")
    Map<String, Object> getOrder(@PathVariable("id") Long id);
}
'@

Write-TextFile "cart-service/src/main/java/com/shopstream/cart/config/RequestIdFilter.java" @'
package com.shopstream.cart.config;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

@Component
public class RequestIdFilter extends OncePerRequestFilter {
    private static final Logger log = LoggerFactory.getLogger(RequestIdFilter.class);

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        String requestId = request.getHeader("X-Request-Id");
        if (requestId == null || requestId.isBlank()) {
            requestId = "none";
        }
        log.info("X-Request-Id={} {} {}", requestId, request.getMethod(), request.getRequestURI());
        response.setHeader("X-Request-Id", requestId);
        filterChain.doFilter(request, response);
    }
}
'@

Write-TextFile "cart-service/src/main/java/com/shopstream/cart/service/CartService.java" @'
package com.shopstream.cart.service;

import com.shopstream.cart.client.OrderClient;
import com.shopstream.cart.entity.Cart;
import com.shopstream.cart.entity.CartItem;
import com.shopstream.cart.repository.CartRepository;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
public class CartService {

    private final CartRepository repository;
    private final OrderClient orderClient;

    public CartService(CartRepository repository, OrderClient orderClient) {
        this.repository = repository;
        this.orderClient = orderClient;
    }

    public Cart getCart(String userId) {
        return repository.findById(userId).orElseGet(() -> {
            Cart cart = new Cart();
            cart.setUserId(userId);
            return cart;
        });
    }

    public Cart addItem(String userId, Long productId, Integer quantity) {
        Cart cart = getCart(userId);
        Optional<CartItem> existing = cart.getItems().stream()
                .filter(i -> Objects.equals(i.getProductId(), productId))
                .findFirst();
        if (existing.isPresent()) {
            existing.get().setQuantity(existing.get().getQuantity() + quantity);
        } else {
            cart.getItems().add(new CartItem(productId, quantity));
        }
        return repository.save(cart);
    }

    public Cart updateQuantity(String userId, Long productId, Integer quantity) {
        Cart cart = getCart(userId);
        if (quantity == null || quantity <= 0) {
            cart.getItems().removeIf(i -> Objects.equals(i.getProductId(), productId));
        } else {
            cart.getItems().stream()
                    .filter(i -> Objects.equals(i.getProductId(), productId))
                    .findFirst()
                    .ifPresent(i -> i.setQuantity(quantity));
        }
        return repository.save(cart);
    }

    public Cart removeItem(String userId, Long productId) {
        Cart cart = getCart(userId);
        cart.getItems().removeIf(i -> Objects.equals(i.getProductId(), productId));
        return repository.save(cart);
    }

    public void clearCart(String userId) {
        repository.deleteById(userId);
    }

    public Map<String, Object> checkout(String userId) {
        Cart cart = getCart(userId);
        if (cart.getItems().isEmpty()) {
            throw new IllegalStateException("Cart is empty");
        }

        List<Map<String, Object>> items = cart.getItems().stream().map(i -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("productId", i.getProductId());
            m.put("quantity", i.getQuantity());
            return m;
        }).collect(Collectors.toList());

        Map<String, Object> orderRequest = new LinkedHashMap<>();
        orderRequest.put("items", items);

        Map<String, Object> response = orderClient.createOrder(orderRequest);
        if (response == null || response.get("id") == null) {
            throw new IllegalStateException("Order service did not return an order");
        }

        Long orderId = ((Number) response.get("id")).longValue();
        String status = String.valueOf(response.get("status"));

        long deadline = System.currentTimeMillis() + 5000;
        while ("PENDING".equals(status) && System.currentTimeMillis() < deadline) {
            try {
                Thread.sleep(200);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
            Map<String, Object> order = orderClient.getOrder(orderId);
            if (order != null && order.get("status") != null) {
                status = String.valueOf(order.get("status"));
            }
        }

        boolean cleared = false;
        if ("CONFIRMED".equals(status)) {
            repository.deleteById(userId);
            cleared = true;
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("orderId", orderId);
        result.put("status", status);
        result.put("cartCleared", cleared);
        return result;
    }
}
'@

# ================= search-service =================
Write-TextFile "search-service/pom.xml" @'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.5</version>
        <relativePath/>
    </parent>
    <groupId>com.shopstream</groupId>
    <artifactId>search-service</artifactId>
    <version>1.0.0</version>
    <name>search-service</name>
    <properties>
        <java.version>17</java.version>
        <spring-cloud.version>2023.0.1</spring-cloud.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-elasticsearch</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.kafka</groupId>
            <artifactId>spring-kafka</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-netflix-eureka-client</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-config</artifactId>
        </dependency>
    </dependencies>
    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
'@

Write-TextFile "search-service/src/main/resources/application.yml" @'
spring:
  application:
    name: search-service
  config:
    import: optional:configserver:http://config-server:8888
'@

Write-TextFile "search-service/src/main/java/com/shopstream/search/SearchServiceApplication.java" @'
package com.shopstream.search;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;

@SpringBootApplication
@EnableDiscoveryClient
public class SearchServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(SearchServiceApplication.class, args);
    }
}
'@

Write-TextFile "search-service/src/main/java/com/shopstream/search/config/RequestIdFilter.java" @'
package com.shopstream.search.config;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

@Component
public class RequestIdFilter extends OncePerRequestFilter {
    private static final Logger log = LoggerFactory.getLogger(RequestIdFilter.class);

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        String requestId = request.getHeader("X-Request-Id");
        if (requestId == null || requestId.isBlank()) {
            requestId = "none";
        }
        log.info("X-Request-Id={} {} {}", requestId, request.getMethod(), request.getRequestURI());
        response.setHeader("X-Request-Id", requestId);
        filterChain.doFilter(request, response);
    }
}
'@

Write-TextFile "search-service/src/main/java/com/shopstream/search/listener/ProductEventListener.java" @'
package com.shopstream.search.listener;

import com.shopstream.search.document.ProductDocument;
import com.shopstream.search.event.ProductEvent;
import com.shopstream.search.repository.ProductSearchRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
public class ProductEventListener {

    private static final Logger log = LoggerFactory.getLogger(ProductEventListener.class);

    private final ProductSearchRepository repository;

    public ProductEventListener(ProductSearchRepository repository) {
        this.repository = repository;
    }

    @KafkaListener(topics = "${app.topics.product-events}", groupId = "search-service")
    public void onProductEvent(ProductEvent event) {
        if (event == null || event.getProductId() == null) {
            return;
        }

        log.info("Received product event {} for product {}", event.getEventType(), event.getProductId());

        if ("ProductDeleted".equals(event.getEventType())) {
            repository.deleteById(event.getProductId());
            return;
        }

        ProductDocument doc = new ProductDocument();
        doc.setId(event.getProductId());
        doc.setName(event.getName());
        doc.setDescription(event.getDescription());
        doc.setCategory(event.getCategory());
        doc.setPrice(event.getPrice());
        doc.setStock(event.getStock());
        repository.save(doc);
    }
}
'@

# ================= notification-service =================
Write-TextFile "notification-service/pom.xml" @'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.5</version>
        <relativePath/>
    </parent>
    <groupId>com.shopstream</groupId>
    <artifactId>notification-service</artifactId>
    <version>1.0.0</version>
    <name>notification-service</name>
    <properties>
        <java.version>17</java.version>
        <spring-cloud.version>2023.0.1</spring-cloud.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.kafka</groupId>
            <artifactId>spring-kafka</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-netflix-eureka-client</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-config</artifactId>
        </dependency>
    </dependencies>
    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
'@

Write-TextFile "notification-service/src/main/resources/application.yml" @'
spring:
  application:
    name: notification-service
  config:
    import: optional:configserver:http://config-server:8888
'@

Write-TextFile "notification-service/src/main/java/com/shopstream/notification/NotificationServiceApplication.java" @'
package com.shopstream.notification;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;

@SpringBootApplication
@EnableDiscoveryClient
public class NotificationServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(NotificationServiceApplication.class, args);
    }
}
'@

Write-TextFile "notification-service/src/main/java/com/shopstream/notification/listener/NotificationListener.java" @'
package com.shopstream.notification.listener;

import com.shopstream.notification.event.InventoryEvent;
import com.shopstream.notification.event.OrderEvent;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
public class NotificationListener {

    private static final Logger log = LoggerFactory.getLogger(NotificationListener.class);

    @KafkaListener(topics = "${app.topics.order-events}", groupId = "notification-service",
            properties = {"spring.json.value.default.type=com.shopstream.notification.event.OrderEvent"})
    public void onOrderEvent(OrderEvent event) {
        if (event == null) return;
        if ("OrderConfirmed".equals(event.getEventType()) || "OrderRejected".equals(event.getEventType())) {
            log.info("EMAIL: Order {} final status is {}", event.getOrderId(), event.getEventType());
        } else {
            log.info("Notification: received order event {} for order {}", event.getEventType(), event.getOrderId());
        }
    }

    @KafkaListener(topics = "${app.topics.inventory-events}", groupId = "notification-service",
            properties = {"spring.json.value.default.type=com.shopstream.notification.event.InventoryEvent"})
    public void onInventoryEvent(InventoryEvent event) {
        if (event == null) return;
        log.info("Notification: inventory event {} for order {} ({})",
                event.getEventType(), event.getOrderId(), event.getReason());
    }
}
'@

# ================= docker-compose.yml =================
Write-TextFile "docker-compose.yml" @'
services:
  discovery-server:
    build: ./discovery-server
    container_name: discovery-server

  config-server:
    build: ./config-server
    container_name: config-server
    volumes:
      - ./config-repo:/config-repo:ro

  kafka:
    image: apache/kafka:3.7.0
    container_name: kafka
    environment:
      KAFKA_NODE_ID: 1
      KAFKA_PROCESS_ROLES: broker,controller
      KAFKA_LISTENERS: PLAINTEXT://0.0.0.0:29092,CONTROLLER://0.0.0.0:29093
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://kafka:29092
      KAFKA_LISTENER_SECURITY_PROTOCOL_MAP: CONTROLLER:PLAINTEXT,PLAINTEXT:PLAINTEXT
      KAFKA_CONTROLLER_LISTENER_NAMES: CONTROLLER
      KAFKA_INTER_BROKER_LISTENER_NAME: PLAINTEXT
      KAFKA_CONTROLLER_QUORUM_VOTERS: 1@kafka:29093
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1
      KAFKA_TRANSACTION_STATE_LOG_REPLICATION_FACTOR: 1
      KAFKA_TRANSACTION_STATE_LOG_MIN_ISR: 1
      KAFKA_GROUP_INITIAL_REBALANCE_DELAY_MS: 0
    healthcheck:
      test: ["CMD-SHELL", "/opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:29092 --list >/dev/null 2>&1 || exit 1"]
      interval: 10s
      timeout: 5s
      retries: 20

  elasticsearch:
    image: docker.elastic.co/elasticsearch/elasticsearch:8.12.2
    container_name: elasticsearch
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=false
      - ES_JAVA_OPTS=-Xms512m -Xmx512m
    healthcheck:
      test: ["CMD-SHELL", "curl -sf http://localhost:9200 >/dev/null || exit 1"]
      interval: 10s
      timeout: 5s
      retries: 20

  redis:
    image: redis:7-alpine
    container_name: redis
    command: ["redis-server", "--requirepass", "redispass"]
    healthcheck:
      test: ["CMD", "redis-cli", "-a", "redispass", "ping"]
      interval: 5s
      timeout: 5s
      retries: 20

  mysql-product:
    image: mysql:8.0
    container_name: mysql-product
    environment:
      MYSQL_DATABASE: product_db
      MYSQL_USER: product_user
      MYSQL_PASSWORD: product_pass
      MYSQL_ROOT_PASSWORD: root_pass
    volumes:
      - mysql_product_data:/var/lib/mysql
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-proot_pass"]
      interval: 5s
      timeout: 5s
      retries: 20

  mysql-order:
    image: mysql:8.0
    container_name: mysql-order
    environment:
      MYSQL_DATABASE: order_db
      MYSQL_USER: order_user
      MYSQL_PASSWORD: order_pass
      MYSQL_ROOT_PASSWORD: root_pass
    volumes:
      - mysql_order_data:/var/lib/mysql
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-proot_pass"]
      interval: 5s
      timeout: 5s
      retries: 20

  product-service:
    build: ./product-service
    environment:
      EUREKA_CLIENT_SERVICEURL_DEFAULTZONE: http://discovery-server:8761/eureka/
    depends_on:
      mysql-product:
        condition: service_healthy
      kafka:
        condition: service_healthy
      redis:
        condition: service_healthy
      discovery-server:
        condition: service_started
      config-server:
        condition: service_started

  order-service:
    build: ./order-service
    container_name: order-service
    environment:
      EUREKA_CLIENT_SERVICEURL_DEFAULTZONE: http://discovery-server:8761/eureka/
    depends_on:
      mysql-order:
        condition: service_healthy
      kafka:
        condition: service_healthy
      discovery-server:
        condition: service_started
      config-server:
        condition: service_started

  notification-service:
    build: ./notification-service
    container_name: notification-service
    environment:
      EUREKA_CLIENT_SERVICEURL_DEFAULTZONE: http://discovery-server:8761/eureka/
    depends_on:
      kafka:
        condition: service_healthy
      discovery-server:
        condition: service_started
      config-server:
        condition: service_started

  search-service:
    build: ./search-service
    container_name: search-service
    environment:
      EUREKA_CLIENT_SERVICEURL_DEFAULTZONE: http://discovery-server:8761/eureka/
    depends_on:
      elasticsearch:
        condition: service_healthy
      kafka:
        condition: service_healthy
      discovery-server:
        condition: service_started
      config-server:
        condition: service_started

  cart-service:
    build: ./cart-service
    container_name: cart-service
    environment:
      EUREKA_CLIENT_SERVICEURL_DEFAULTZONE: http://discovery-server:8761/eureka/
    depends_on:
      redis:
        condition: service_healthy
      discovery-server:
        condition: service_started
      config-server:
        condition: service_started

  api-gateway:
    build: ./api-gateway
    container_name: api-gateway
    ports:
      - "8080:8080"
    environment:
      EUREKA_CLIENT_SERVICEURL_DEFAULTZONE: http://discovery-server:8761/eureka/
    depends_on:
      discovery-server:
        condition: service_started
      config-server:
        condition: service_started

volumes:
  mysql_product_data:
  mysql_order_data:
'@

Set-Content -Path "README.md" -Value "# ShopStream`n`nRun: docker compose up -d --build --scale product-service=2`n" -Encoding ascii
Write-Host "Step 5 applied successfully."