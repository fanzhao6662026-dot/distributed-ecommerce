package com.shopstream.order.service;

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
import org.springframework.web.client.RestTemplate;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class OrderService {

    private final OrderRepository repository;
    private final RestTemplate restTemplate;
    private final KafkaTemplate<String, Object> kafkaTemplate;
    private final String productServiceUrl;

    public OrderService(OrderRepository repository,
                        RestTemplate restTemplate,
                        KafkaTemplate<String, Object> kafkaTemplate,
                        @Value("${product.service.url}") String productServiceUrl) {
        this.repository = repository;
        this.restTemplate = restTemplate;
        this.kafkaTemplate = kafkaTemplate;
        this.productServiceUrl = productServiceUrl;
    }

    public Order createOrder(CreateOrderRequest request) {
        Order order = new Order();
        double total = 0.0;

        for (CreateOrderRequest.ItemRequest itemReq : request.getItems()) {
            ProductDto product = restTemplate.getForObject(
                    productServiceUrl + "/products/" + itemReq.getProductId(),
                    ProductDto.class
            );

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
        kafkaTemplate.send("order-events", String.valueOf(saved.getId()), event);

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
        kafkaTemplate.send("order-events", String.valueOf(orderId), event);
    }
}
