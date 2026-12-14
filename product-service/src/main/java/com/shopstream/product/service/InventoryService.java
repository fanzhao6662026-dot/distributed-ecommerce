package com.shopstream.product.service;

import com.shopstream.product.entity.ProcessedOrder;
import com.shopstream.product.entity.Product;
import com.shopstream.product.event.InventoryEvent;
import com.shopstream.product.event.OrderEvent;
import com.shopstream.product.repository.ProcessedOrderRepository;
import com.shopstream.product.repository.ProductRepository;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;

@Service
public class InventoryService {

    private final ProductRepository productRepository;
    private final ProcessedOrderRepository processedOrderRepository;
    private final KafkaTemplate<String, Object> kafkaTemplate;

    public InventoryService(ProductRepository productRepository,
                            ProcessedOrderRepository processedOrderRepository,
                            KafkaTemplate<String, Object> kafkaTemplate) {
        this.productRepository = productRepository;
        this.processedOrderRepository = processedOrderRepository;
        this.kafkaTemplate = kafkaTemplate;
    }

    @Transactional
    public void handleOrderEvent(OrderEvent event) {
        if (event == null || !"OrderPlaced".equals(event.getEventType()) || event.getOrderId() == null) {
            return;
        }

        Long orderId = event.getOrderId();
        if (processedOrderRepository.existsById(orderId)) {
            return;
        }

        boolean enough = true;
        List<Product> products = new ArrayList<>();

        if (event.getItems() == null || event.getItems().isEmpty()) {
            enough = false;
        } else {
            for (OrderEvent.OrderItemDto item : event.getItems()) {
                Product product = productRepository.findById(item.getProductId()).orElse(null);
                if (product == null || product.getStock() == null || product.getStock() < item.getQuantity()) {
                    enough = false;
                    break;
                }
                products.add(product);
            }
        }

        InventoryEvent out = new InventoryEvent();
        out.setOrderId(orderId);

        if (enough) {
            for (int i = 0; i < products.size(); i++) {
                Product product = products.get(i);
                product.setStock(product.getStock() - event.getItems().get(i).getQuantity());
                productRepository.save(product);
            }
            processedOrderRepository.save(new ProcessedOrder(orderId, "StockReserved"));
            out.setEventType("StockReserved");
        } else {
            processedOrderRepository.save(new ProcessedOrder(orderId, "StockRejected"));
            out.setEventType("StockRejected");
            out.setReason("Insufficient stock or unknown product");
        }

        kafkaTemplate.send("inventory-events", String.valueOf(orderId), out);
    }
}
