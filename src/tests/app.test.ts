import { describe, test, expect, beforeAll, afterAll } from 'vitest';
import { buildApp } from '../app.js';
import type { FastifyInstance } from 'fastify';

describe('App', () => {
  let app: FastifyInstance;

  beforeAll(async () => {
    app = await buildApp({ logger: false });
  });

  afterAll(async () => {
    if (app) {
      await app.close();
    }
  });

  test('GET / should return welcome message', async () => {
    const response = await app.inject({
      method: 'GET',
      url: '/'
    });

    expect(response.statusCode).toBe(200);
    expect(JSON.parse(response.body)).toEqual({
      message: 'Hello Fastify with TypeScript!',
      version: '1.0.0'
    });
  });

  test('GET /health should return health status', async () => {
    const response = await app.inject({
      method: 'GET',
      url: '/health'
    });

    expect(response.statusCode).toBe(200);
    const body = JSON.parse(response.body);
    expect(body.status).toBe('OK');
    expect(body).toHaveProperty('timestamp');
    expect(body).toHaveProperty('uptime');
  });
});

// to bypass auth 
// test('GET / should return welcome message', async () => {
//   const response = await app.inject({
//     method: 'GET',
//     url: '/',
//     headers: {
//       authorization: process.env.TEST_API_KEY 
//     }
//   });

//   expect(response.statusCode).toBe(200);
//   expect(JSON.parse(response.body)).toEqual({
//     message: 'Hello Fastify with TypeScript!',
//     version: '1.0.0'
//   });
// });