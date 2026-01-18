package com.example.forexservice;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class ForexController {

    private final ForexService forexService;

    public ForexController(ForexService forexService) {
        this.forexService = forexService;
    }

    @GetMapping("/exchange-rate/from/{from}/to/{to}")
    public ExchangeRate getRate(@PathVariable String from, @PathVariable String to) {
        double rate = forexService.getRate(from, to);
        return new ExchangeRate(from, to, rate);
    }
}

