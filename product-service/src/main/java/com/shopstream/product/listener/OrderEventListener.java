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
