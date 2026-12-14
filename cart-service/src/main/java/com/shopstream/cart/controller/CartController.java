package com.shopstream.cart.controller;

import com.shopstream.cart.entity.Cart;
import com.shopstream.cart.service.CartService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/carts")
public class CartController {

    private final CartService service;

    public CartController(CartService service) {
        this.service = service;
    }

    @GetMapping("/{userId}")
    public Cart getCart(@PathVariable String userId) {
        return service.getCart(userId);
    }

    @PostMapping("/{userId}/items")
    public Cart addItem(@PathVariable String userId,
                        @RequestBody Map<String, Object> body) {
        Long productId = ((Number) body.get("productId")).longValue();
        Integer quantity = ((Number) body.get("quantity")).intValue();
        return service.addItem(userId, productId, quantity);
    }

    @PutMapping("/{userId}/items/{productId}")
    public Cart updateQuantity(@PathVariable String userId,
                               @PathVariable Long productId,
                               @RequestBody Map<String, Object> body) {
        Integer quantity = ((Number) body.get("quantity")).intValue();
        return service.updateQuantity(userId, productId, quantity);
    }

    @DeleteMapping("/{userId}/items/{productId}")
    public Cart removeItem(@PathVariable String userId, @PathVariable Long productId) {
        return service.removeItem(userId, productId);
    }

    @DeleteMapping("/{userId}")
    public void clearCart(@PathVariable String userId) {
        service.clearCart(userId);
    }

    @PostMapping("/{userId}/checkout")
    public ResponseEntity<Map<String, Object>> checkout(@PathVariable String userId) {
        Map<String, Object> result = service.checkout(userId);
        String status = String.valueOf(result.get("status"));
        if ("CONFIRMED".equals(status)) {
            return ResponseEntity.ok(result);
        }
        if ("REJECTED".equals(status)) {
            return ResponseEntity.status(HttpStatus.CONFLICT).body(result);
        }
        return ResponseEntity.status(HttpStatus.ACCEPTED).body(result);
    }
}
