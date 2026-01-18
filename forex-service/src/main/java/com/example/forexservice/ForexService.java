package com.example.forexservice;

import com.github.benmanes.caffeine.cache.Cache;
import com.github.benmanes.caffeine.cache.Caffeine;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.Map;
import java.util.concurrent.TimeUnit;

@Service
public class ForexService {

    private final RestTemplate restTemplate;
    private final Cache<String, Double> rateCache;

    public ForexService(RestTemplate restTemplate) {
        this.restTemplate = restTemplate;
        this.rateCache = Caffeine.newBuilder()
                .expireAfterWrite(5, TimeUnit.MINUTES)
                .maximumSize(100)
                .build();
    }

    public double getRate(String from, String to) {
        String cacheKey = from + "-" + to;
        return rateCache.get(cacheKey, key -> fetchRateFromApi(from, to));
    }

    private double fetchRateFromApi(String from, String to) {
        String url = "https://api.exchangerate-api.com/v4/latest/" + from;
        try {
            ResponseEntity<Map> response = restTemplate.getForEntity(url, Map.class);
            Map<String, Object> body = response.getBody();
            return ((Map<String, Double>) body.get("rates")).get(to);
        } catch (Exception e) {
            return 70.0; // fallback
        }
    }
}

