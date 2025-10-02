import { test, expect, beforeEach, afterEach, vi, describe } from 'vitest';
import Fastify, { FastifyInstance } from 'fastify';
import customerRoutes from '../routes/api/customers/index.js';

describe('Customer Routes', () => {
  let fastify: FastifyInstance;

  beforeEach(async () => {
    fastify = Fastify();
    
    // Mock the customerService
    fastify.decorate('customerService', {
        getAllCustomers: vi.fn(),
        getCustomerByUuid: vi.fn(),
        createCustomer: vi.fn()
    });
    
    // Mock the orderService
    fastify.decorate('orderService', {
        getAllOrders: vi.fn(),
        getOrderByUuid: vi.fn(),
        getOrdersByCustomerId: vi.fn()
    });
    
    await fastify.register(customerRoutes, { prefix: '/customers' });
  });

  afterEach(async () => {
    await fastify.close();
  });

  describe('GET /', () => {
    test('should return all customers successfully', async () => {
      const mockCustomers = [
        { id: '1', uuid: 'uuid-1', name: 'Doe', first_name: 'John', email: 'john@example.com' },
        { id: '2', uuid: 'uuid-2', name: 'Smith', first_name: 'Jane', email: 'jane@example.com' }
      ];

      vi.mocked(fastify.customerService.getAllCustomers).mockResolvedValue(mockCustomers);

      const response = await fastify.inject({
        method: 'GET',
        url: '/customers'
      });

      expect(response.statusCode).toBe(200);
      expect(response.json()).toEqual({ customers: mockCustomers });
      expect(fastify.customerService.getAllCustomers).toHaveBeenCalledOnce();
    });

    test('should return 500 when service throws an error', async () => {
      vi.mocked(fastify.customerService.getAllCustomers).mockRejectedValue(
        new Error('Database error')
      );

      const response = await fastify.inject({
        method: 'GET',
        url: '/customers'
      });

      expect(response.statusCode).toBe(500);
      expect(response.json()).toEqual({ error: 'Failed to fetch customers' });
    });
  });

  describe('GET /:uuid', () => {
    test('should return a customer by UUID', async () => {
      const mockCustomer = {
        id: '1',
        uuid: '123e4567-e89b-12d3-a456-426614174000',
        name: 'Doe',
        first_name: 'John',
        email: 'john@example.com'
      };

      vi.mocked(fastify.customerService.getCustomerByUuid).mockResolvedValue(mockCustomer);

      const response = await fastify.inject({
        method: 'GET',
        url: '/customers/123e4567-e89b-12d3-a456-426614174000'
      });

      expect(response.statusCode).toBe(200);
      expect(response.json()).toEqual({ customer: mockCustomer });
      expect(fastify.customerService.getCustomerByUuid).toHaveBeenCalledWith('123e4567-e89b-12d3-a456-426614174000');
    });

    test('should return 404 when customer not found', async () => {
      vi.mocked(fastify.customerService.getCustomerByUuid).mockResolvedValue(null);

      const response = await fastify.inject({
        method: 'GET',
        url: '/customers/123e4567-e89b-12d3-a456-426614174001'
      });

      expect(response.statusCode).toBe(404);
      expect(response.json()).toEqual({ error: 'Customer not found' });
    });

    test('should return 500 when service throws an error', async () => {
      vi.mocked(fastify.customerService.getCustomerByUuid).mockRejectedValue(
        new Error('Database error')
      );

      const response = await fastify.inject({
        method: 'GET',
        url: '/customers/123e4567-e89b-12d3-a456-426614174000'
      });

      expect(response.statusCode).toBe(500);
      expect(response.json()).toEqual({ error: 'Failed to fetch customer' });
    });
  });

  describe('GET /:uuid/orders', () => {
    test('should return all orders for a customer', async () => {
      const customerUuid = '123e4567-e89b-12d3-a456-426614174000';
      const mockOrders = [
        {
          id: '1',
          uuid: '223e4567-e89b-12d3-a456-426614174000',
          customer_uuid: customerUuid,
          order_date: '2025-01-15T10:00:00Z',
          status: 'completed',
          total_amount: 100.50
        },
        {
          id: '2',
          uuid: '323e4567-e89b-12d3-a456-426614174000',
          customer_uuid: customerUuid,
          order_date: '2025-01-20T14:30:00Z',
          status: 'pending',
          total_amount: 250.00
        }
      ];

      vi.mocked(fastify.orderService.getOrdersByCustomerId).mockResolvedValue(mockOrders);

      const response = await fastify.inject({
        method: 'GET',
        url: `/customers/${customerUuid}/orders`
      });

      expect(response.statusCode).toBe(200);
      expect(response.json()).toEqual(mockOrders);
      expect(fastify.orderService.getOrdersByCustomerId).toHaveBeenCalledWith(customerUuid);
    });

    test('should return empty array when customer has no orders', async () => {
      const customerUuid = '123e4567-e89b-12d3-a456-426614174000';
      vi.mocked(fastify.orderService.getOrdersByCustomerId).mockResolvedValue([]);

      const response = await fastify.inject({
        method: 'GET',
        url: `/customers/${customerUuid}/orders`
      });

      expect(response.statusCode).toBe(200);
      expect(response.json()).toEqual([]);
    });

    test('should return 500 when service throws an error', async () => {
      const customerUuid = '123e4567-e89b-12d3-a456-426614174000';
      vi.mocked(fastify.orderService.getOrdersByCustomerId).mockRejectedValue(
        new Error('Database error')
      );

      const response = await fastify.inject({
        method: 'GET',
        url: `/customers/${customerUuid}/orders`
      });

      expect(response.statusCode).toBe(500);
      expect(response.json()).toEqual({ error: 'Failed to fetch customer orders' });
    });
  });

  describe('POST /', () => {
    test('should create a new customer successfully', async () => {
      const newCustomerData = {
        name: 'Doe',
        first_name: 'John',
        email: 'john@example.com'
      };

      const mockCreatedCustomer = {
        id: '1',
        ...newCustomerData
      };

      vi.mocked(fastify.customerService.createCustomer).mockResolvedValue(mockCreatedCustomer);

      const response = await fastify.inject({
        method: 'POST',
        url: '/customers',
        payload: newCustomerData
      });

      expect(response.statusCode).toBe(201);
      expect(response.json()).toEqual({ customer: mockCreatedCustomer });
      expect(fastify.customerService.createCustomer).toHaveBeenCalledWith({
        ...newCustomerData,
        password: 'defaultPassword'
      });
    });

    test('should return 500 when service throws an error', async () => {
      const newCustomerData = {
        name: 'Doe',
        first_name: 'John',
        email: 'john@example.com'
      };

      vi.mocked(fastify.customerService.createCustomer).mockRejectedValue(
        new Error('Database error')
      );

      const response = await fastify.inject({
        method: 'POST',
        url: '/customers',
        payload: newCustomerData
      });

      expect(response.statusCode).toBe(500);
      expect(response.json()).toEqual({ error: 'Failed to create customer' });
    });
  });
});