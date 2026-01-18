package com.example.currencyconversionservice;

import io.github.resilience4j.circuitbreaker.annotation.CircuitBreaker;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.RestTemplate;

@RestController
public class ConversionController {

    private final RestTemplate restTemplate;

    public ConversionController(RestTemplate restTemplate) {
        this.restTemplate = restTemplate;
    }

    @GetMapping("/convert/from/{from}/to/{to}/amount/{amount}")
    @CircuitBreaker(name = "forex", fallbackMethod = "fallbackConversion")
    public double convert(@PathVariable String from, @PathVariable String to, @PathVariable double amount) {
        ExchangeRate rate = restTemplate.getForObject(
            "http://forex-service:8000/exchange-rate/from/" + from + "/to/" + to, ExchangeRate.class);
        return amount * rate.getRate();
    }

    public double fallbackConversion(String from, String to, double amount, Throwable t) {
        return amount * 70.0; // fallback
    }
}

