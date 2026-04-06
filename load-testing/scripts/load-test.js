import http from 'k6/http';
import { check, group, sleep } from 'k6';

const urlConfig = JSON.parse(open('../config/urls.json'));

export const options = {
  stages: [
    { duration: '30s', target: 5 },
    { duration: '1m', target: 50 || 20 },
    { duration: '30s', target: 0 },
  ],
  thresholds: urlConfig.thresholds,
};

export default function () {
  const testType = __ENV.TEST_TYPE || 'rest'; // 'rest' or 'graphql'
  
  const params = {
    headers: {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
      'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
    },
    compression: 'gzip',
    timeout: '60s',
    redirects: 5,
  };

  if (testType === 'graphql') {
    testGraphQL(params);
  } else {
    testREST(params);
  }
}

function testREST(params) {
  const baseURL = urlConfig.baseUrl;
  
  urlConfig.endpoints.forEach((endpoint) => {
    group(`Request: ${endpoint.name}`, () => {
      const res = http.get(baseURL + endpoint.path, params);
      check(res, {
        'status ok': (r) => r.status < 400,
        'response received': (r) => r.body && r.body.length > 0,
        'response time < 2s': (r) => r.timings.duration < 2000,
      });
    });
    sleep(1);
  });
}

function testGraphQL(params) {
  const graphqlConfig = urlConfig.graphql;
  const baseURL = graphqlConfig.baseUrl;
  
  graphqlConfig.queries.forEach((query) => {
    group(`GraphQL: ${query.name}`, () => {
      const payload = JSON.stringify({
        query: query.query,
        variables: query.variables,
        operationName: 'Products'
      });
      
      const graphqlParams = {
        ...params,
        headers: {
          ...params.headers,
          'Content-Type': 'application/json',
        }
      };
      
      const res = http.post(baseURL, payload, graphqlParams);
      check(res, {
        'status ok': (r) => r.status < 400,
        'response received': (r) => r.body && r.body.length > 0,
        'response time < 2s': (r) => r.timings.duration < 2000,
        'no graphql errors': (r) => !r.body.includes('"errors"'),
      });
    });
    sleep(1);
  });
}
