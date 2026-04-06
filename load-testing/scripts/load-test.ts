import http from 'k6/http';
import { check, group, sleep } from 'k6';

// K6 options and thresholds
export const options = {
  stages: [
    { duration: '2m', target: 20 },  // Ramp-up to 20 users
    { duration: '3m', target: 50 },  // Ramp-up to 50 users
    { duration: '2m', target: 100 }, // Ramp-up to 100 users
    { duration: '3m', target: 100 }, // Stay at 100 users
    { duration: '2m', target: 0 },   // Ramp-down to 0 users
  ],
  thresholds: {
    'http_req_duration': ['p(95)<500', 'p(99)<1000'], // 95th percentile < 500ms, 99th < 1000ms
    'http_req_failed': ['rate<0.1'], // Less than 10% errors
    'http_requests': ['rate>100'], // At least 100 requests per second
  },
};

const BASE_URL = 'https://shop.se.com/pro/us/en/';

export default function () {
  group('Load Test - Shop SE', () => {
    // Test 1: Homepage load
    group('Homepage Load', () => {
      const res = http.get(BASE_URL, {
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
          'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
        },
      });

      check(res, {
        'status is 200': (r) => r.status === 200,
        'response time < 2000ms': (r) => r.timings.duration < 2000,
        'page contains expected content': (r) => r.body.includes('shop') || r.body.includes('product'),
      });
    });

    sleep(1);

    // Test 2: Product catalogue/listings
    group('Product Page Load', () => {
      const productPageRes = http.get(`${BASE_URL}products`, {
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
      });

      check(productPageRes, {
        'product page status 200 or 301': (r) => r.status === 200 || r.status === 301,
        'product page response time < 3000ms': (r) => r.timings.duration < 3000,
      });
    });

    sleep(1);

    // Test 3: Search functionality
    group('Search Functionality', () => {
      const searchRes = http.get(`${BASE_URL}search?q=product`, {
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
      });

      check(searchRes, {
        'search response status success': (r) => r.status < 400,
        'search response time < 2500ms': (r) => r.timings.duration < 2500,
      });
    });

    sleep(2);
  });
}
