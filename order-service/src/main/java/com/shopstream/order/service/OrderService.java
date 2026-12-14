package com.shopstream.order.service;

import com.shopstream.order.controller.CreateOrderRequest;
import com.shopstream.order.controller.ProductDto;
import com.shopstream.order.entity.Order;
import com.shopstream.order.entity.OrderItem;
import com.shopstream.order.repository.OrderRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

@Service
public class OrderService {

    private final OrderRepository repository;
    private final RestTemplate restTemplate;
    private final String productServiceUrl;

    public OrderService(OrderRepository repository,
                        RestTemplate restTemplate,
                        @Value("${product.service.url}") String productServiceUrl) {
        this.repository = repository;
        this.restTemplate = restTemplate;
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
        return repository.save(order);
    }

    public Order getOrder(Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new RuntimeException("Order not found: " + id));
    }
}
