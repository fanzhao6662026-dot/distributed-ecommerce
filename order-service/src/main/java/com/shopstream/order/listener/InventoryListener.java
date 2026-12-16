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
