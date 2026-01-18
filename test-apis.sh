#!/bin/bash

# Quick test script for Currency Conversion System
# Tests all endpoints after services are running

BASE_URL="http://localhost:8765"
EUREKA_URL="http://localhost:8761"

echo "=========================================="
echo "Currency Conversion System - API Tests"
echo "=========================================="
echo ""

# Check if services are running
echo "Checking service health..."
if ! curl -s "$EUREKA_URL" > /dev/null; then
    echo "❌ Eureka Server is not running (http://localhost:8761)"
    exit 1
fi
echo "✅ Eureka Server is running"
echo ""

# Test Eureka Dashboard
echo "Testing Eureka Dashboard..."
echo "Open in browser: $EUREKA_URL"
echo ""

# Test Forex Service
echo "Testing Forex Service..."
echo "GET $BASE_URL/api/forex/exchange-rate/from/USD/to/INR"
FOREX_RESPONSE=$(curl -s "$BASE_URL/api/forex/exchange-rate/from/USD/to/INR")
echo "Response: $FOREX_RESPONSE"
echo ""

# Test Currency Conversion Service
echo "Testing Currency Conversion Service..."
echo "GET $BASE_URL/api/convert/convert/from/USD/to/INR/amount/100"
CONVERT_RESPONSE=$(curl -s "$BASE_URL/api/convert/convert/from/USD/to/INR/amount/100")
echo "Response: $CONVERT_RESPONSE"
echo ""

# Test with different currencies
echo "Testing with GBP to EUR..."
echo "GET $BASE_URL/api/forex/exchange-rate/from/GBP/to/EUR"
FOREX_RESPONSE=$(curl -s "$BASE_URL/api/forex/exchange-rate/from/GBP/to/EUR")
echo "Response: $FOREX_RESPONSE"
echo ""

# Test conversion with different amount
echo "Testing conversion with 500 USD to INR..."
echo "GET $BASE_URL/api/convert/convert/from/USD/to/INR/amount/500"
CONVERT_RESPONSE=$(curl -s "$BASE_URL/api/convert/convert/from/USD/to/INR/amount/500")
echo "Response: $CONVERT_RESPONSE"
echo ""

echo "=========================================="
echo "All tests completed!"
echo "=========================================="

