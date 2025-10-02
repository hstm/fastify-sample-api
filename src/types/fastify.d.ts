import { PrismaClient } from '../../generated/prisma.js';
import { FastifyRequest, FastifyReply } from 'fastify';
import { CustomerService } from '../services/customerService.js'
import { OrderService } from '../services/orderService.js'

type OrderService = {
  getAllOrders: () => Promise<any>;
  getOrderByUuid: (uuid: string) => Promise<any>;
  getOrdersByCustomerId: (customer_uuid: string) => Promise<any>;
};

type CustomerService = {
  // Add your customer service methods here
  getAllCustomers: () => Promise<any>;
  getCustomerByUuid: (uuid: string) => Promise<any>;
  createCustomer: (data: { name: string; first_name: string; email: string; password: string }) => Promise<any>;
};

declare module 'fastify' {
  interface FastifyInstance {
    prisma: PrismaClient;
    customerService: CustomerService;
    orderService: OrderService;
    verifyApiKey(request: FastifyRequest, reply: FastifyReply): Promise<void>
    auth(functions: Array<(request: FastifyRequest, reply: FastifyReply) => Promise<void>>): (request: FastifyRequest, reply: FastifyReply) => Promise<void>
  }
}

// This empty export is crucial - it makes TypeScript treat this as a module
export {};