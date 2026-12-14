package com.shopstream.product.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "processed_orders")
public class ProcessedOrder {
    @Id
    private Long orderId;
    private String result;

    public ProcessedOrder() {}

    public ProcessedOrder(Long orderId, String result) {
        this.orderId = orderId;
        this.result = result;
    }

    public Long getOrderId() { return orderId; }
    public void setOrderId(Long orderId) { this.orderId = orderId; }

    public String getResult() { return result; }
    public void setResult(String result) { this.result = result; }
}
