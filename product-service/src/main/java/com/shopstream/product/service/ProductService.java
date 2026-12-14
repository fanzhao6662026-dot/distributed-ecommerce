package com.shopstream.product.service;

import com.shopstream.product.entity.Product;
import com.shopstream.product.event.ProductEvent;
import com.shopstream.product.repository.ProductRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class ProductService {

    private static final Logger log = LoggerFactory.getLogger(ProductService.class);

    private final ProductRepository repository;
    private final KafkaTemplate<String, Object> kafkaTemplate;

    public ProductService(ProductRepository repository, KafkaTemplate<String, Object> kafkaTemplate) {
        this.repository = repository;
        this.kafkaTemplate = kafkaTemplate;
    }

    public List<Product> findAll() {
        return repository.findAll();
    }

    @Cacheable(value = "products", key = "#id")
    public Product findById(Long id) {
        log.info("Loading product {} from database (cache miss)", id);
        return repository.findById(id)
                .orElseThrow(() -> new RuntimeException("Product not found: " + id));
    }

    public Product create(Product product) {
        product.setId(null);
        Product saved = repository.save(product);
        publish(saved, "ProductCreated");
        return saved;
    }

    @CacheEvict(value = "products", key = "#id")
    public Product update(Long id, Product updated) {
        Product existing = findById(id);
        existing.setName(updated.getName());
        existing.setDescription(updated.getDescription());
        existing.setCategory(updated.getCategory());
        existing.setPrice(updated.getPrice());
        existing.setStock(updated.getStock());
        Product saved = repository.save(existing);
        publish(saved, "ProductUpdated");
        return saved;
    }

    @CacheEvict(value = "products", key = "#id")
    public void delete(Long id) {
        Product existing = findById(id);
        repository.deleteById(id);
        publish(existing, "ProductDeleted");
    }

    private void publish(Product product, String eventType) {
        ProductEvent event = new ProductEvent();
        event.setEventType(eventType);
        event.setProductId(product.getId());
        event.setName(product.getName());
        event.setDescription(product.getDescription());
        event.setCategory(product.getCategory());
        event.setPrice(product.getPrice());
        event.setStock(product.getStock());
        log.info("Publishing {} for product {}", eventType, product.getId());
        kafkaTemplate.send("product-events", String.valueOf(product.getId()), event);
    }
}
