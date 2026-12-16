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
