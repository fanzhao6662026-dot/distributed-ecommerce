package com.shopstream.search.controller;

import com.shopstream.search.document.ProductDocument;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.elasticsearch.core.ElasticsearchOperations;
import org.springframework.data.elasticsearch.core.SearchHit;
import org.springframework.data.elasticsearch.core.SearchHits;
import org.springframework.data.elasticsearch.core.query.Criteria;
import org.springframework.data.elasticsearch.core.query.CriteriaQuery;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/search")
public class SearchController {

    private final ElasticsearchOperations elasticsearchOperations;

    public SearchController(ElasticsearchOperations elasticsearchOperations) {
        this.elasticsearchOperations = elasticsearchOperations;
    }

    @GetMapping
    public Map<String, Object> search(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) Double minPrice,
            @RequestParam(required = false) Double maxPrice,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {

        CriteriaQuery query = new CriteriaQuery(new Criteria());

        if (q != null && !q.isBlank()) {
            Criteria text = new Criteria("name").matches(q)
                    .or(new Criteria("description").matches(q));
            query.addCriteria(text);
        }
        if (category != null && !category.isBlank()) {
            query.addCriteria(new Criteria("category").is(category));
        }
        if (minPrice != null) {
            query.addCriteria(new Criteria("price").greaterThanEqual(minPrice));
        }
        if (maxPrice != null) {
            query.addCriteria(new Criteria("price").lessThanEqual(maxPrice));
        }

        query.setPageable(PageRequest.of(page, size));

        SearchHits<ProductDocument> hits = elasticsearchOperations.search(query, ProductDocument.class);

        List<ProductDocument> items = hits.getSearchHits().stream()
                .map(SearchHit::getContent)
                .collect(Collectors.toList());

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("total", hits.getTotalHits());
        result.put("page", page);
        result.put("size", size);
        result.put("items", items);
        return result;
    }
}
