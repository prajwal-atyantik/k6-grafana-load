// K6 Advanced Configuration
export const options = {
  // Load testing stages: ramp-up, plateau, ramp-down
  stages: [
    { duration: '2m', target: 20, name: 'Ramp-up to 20 users' },
    { duration: '3m', target: 50, name: 'Ramp-up to 50 users' },
    { duration: '2m', target: 100, name: 'Ramp-up to 100 users' },
    { duration: '3m', target: 100, name: 'Stay at 100 users (plateau)' },
    { duration: '2m', target: 0, name: 'Ramp-down to 0 users' },
  ],

  // Thresholds for pass/fail criteria
  thresholds: {
    http_req_duration: [
      'p(95)<500', // 95% of requests should complete within 500ms
      'p(99)<1000', // 99% of requests should complete within 1000ms
    ],
    http_req_failed: ['rate<0.1'], // Error rate should be less than 10%
    http_reqs: ['rate>100'], // Should handle more than 100 requests per second
  },

  // Other options
  batch: 10, // Number of parallel batch requests
  batchPerHost: 6, // Parallel connections per host
  insecureSkipTLSVerify: false,
  tlsCipherSuites: [],
  tlsVersion: 'tlsv1.2',
};

export const k6Config = {
  baseUrl: 'https://shop.se.com/pro/us/en/',
  timeout: '30s',
  maxRetries: 3,
  retryDelay: 1000, // milliseconds
};
