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
