package com.shopstream.search.listener;

import com.shopstream.search.document.ProductDocument;
import com.shopstream.search.event.ProductEvent;
import com.shopstream.search.repository.ProductSearchRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
public class ProductEventListener {

    private static final Logger log = LoggerFactory.getLogger(ProductEventListener.class);

    private final ProductSearchRepository repository;

    public ProductEventListener(ProductSearchRepository repository) {
        this.repository = repository;
    }

    @KafkaListener(topics = "${app.topics.product-events}", groupId = "search-service")
    public void onProductEvent(ProductEvent event) {
        if (event == null || event.getProductId() == null) {
            return;
        }

        log.info("Received product event {} for product {}", event.getEventType(), event.getProductId());

        if ("ProductDeleted".equals(event.getEventType())) {
            repository.deleteById(event.getProductId());
            return;
        }

        ProductDocument doc = new ProductDocument();
        doc.setId(event.getProductId());
        doc.setName(event.getName());
        doc.setDescription(event.getDescription());
        doc.setCategory(event.getCategory());
        doc.setPrice(event.getPrice());
        doc.setStock(event.getStock());
        repository.save(doc);
    }
}
