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
