package com.example.ecommerce.controller;

import com.example.ecommerce.kafka.OrderProducer;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/orders")
public class OrderController {

    private final OrderProducer orderProducer;

    public OrderController(OrderProducer orderProducer) {
        this.orderProducer = orderProducer;
    }

    // 注意：这里改成了 GetMapping，这样你在浏览器地址栏直接按回车就能演示！
    @GetMapping("/{orderId}")
    public String createOrder(
            @PathVariable Long orderId,
            @RequestParam(value = "product", defaultValue = "iPhone 15") String productInfo) {

        // 调用 Kafka 发送消息
        orderProducer.sendOrderEvent(orderId, "用户下单了商品: " + productInfo);

        return "订单 " + orderId + " 创建成功，已通知库存系统！";
    }
}