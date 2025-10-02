import { describe, it, expect, beforeAll, afterAll, vi } from 'vitest';
import Fastify, { FastifyInstance } from 'fastify';
import healthRoute from '../routes/health/index.js';

describe('Health Check Endpoint', () => {
  let app: FastifyInstance;

  beforeAll(async () => {
    app = Fastify();
    
    // Mock Prisma client with all required methods
    const mockPrisma = {
      $queryRaw: vi.fn(),
      $connect: vi.fn(),
      $disconnect: vi.fn(),
      $executeRaw: vi.fn(),
      $transaction: vi.fn(),
      $on: vi.fn(),
      $use: vi.fn(),
      $extends: vi.fn(),
    } as any;

    app.decorate('prisma', mockPrisma);

    // Register the health check route
    await app.register(healthRoute);
    await app.ready();
  });

  afterAll(async () => {
    await app.close();
  });

  it('should return OK status when database is healthy', async () => {
    // Mock successful database connection
    vi.mocked(app.prisma.$queryRaw).mockResolvedValueOnce([{ '?column?': 1 }]);

    const response = await app.inject({
      method: 'GET',
      url: '/',
    });

    expect(response.statusCode).toBe(200);
    
    const body = JSON.parse(response.body);
    expect(body).toHaveProperty('status', 'OK');
    expect(body).toHaveProperty('timestamp');
    expect(body).toHaveProperty('uptime');
    expect(typeof body.uptime).toBe('number');
    expect(new Date(body.timestamp).toString()).not.toBe('Invalid Date');
  });

  it('should return 500 when database connection fails', async () => {
    // Mock database connection failure
    const dbError = new Error('Connection timeout');
    vi.mocked(app.prisma.$queryRaw).mockRejectedValueOnce(dbError);

    const response = await app.inject({
      method: 'GET',
      url: '/',
    });

    expect(response.statusCode).toBe(500);
    
    const body = JSON.parse(response.body);
    expect(body).toHaveProperty('status', 'Database connection failed');
  });
});