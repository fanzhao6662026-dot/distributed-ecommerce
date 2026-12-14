package com.shopstream.order.event;

import java.util.List;

public class OrderEvent {
    private String eventType;
    private Long orderId;
    private List<OrderItemDto> items;
    private String reason;
    private Long timestamp = System.currentTimeMillis();

    public OrderEvent() {}

    public static OrderEvent placed(Long orderId, List<OrderItemDto> items) {
        OrderEvent e = new OrderEvent();
        e.setEventType("OrderPlaced");
        e.setOrderId(orderId);
        e.setItems(items);
        return e;
    }

    public String getEventType() { return eventType; }
    public void setEventType(String eventType) { this.eventType = eventType; }

    public Long getOrderId() { return orderId; }
    public void setOrderId(Long orderId) { this.orderId = orderId; }

    public List<OrderItemDto> getItems() { return items; }
    public void setItems(List<OrderItemDto> items) { this.items = items; }

    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }

    public Long getTimestamp() { return timestamp; }
    public void setTimestamp(Long timestamp) { this.timestamp = timestamp; }

    public static class OrderItemDto {
        private Long productId;
        private Integer quantity;

        public Long getProductId() { return productId; }
        public void setProductId(Long productId) { this.productId = productId; }

        public Integer getQuantity() { return quantity; }
        public void setQuantity(Integer quantity) { this.quantity = quantity; }
    }
}
