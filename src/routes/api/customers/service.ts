// routes/customers/service.ts
import fp from 'fastify-plugin';
import type { FastifyInstance } from 'fastify';

// Standard select pattern - never expose internal IDs
const customerSelect = {
  uuid: true,
  name: true,
  first_name: true,
  email: true,
  created_at: true,
  modified_at: true,
  // Never include: id, password
} as const;

const createCustomerService = (fastify: FastifyInstance) => ({
  async getAllCustomers() {
    return fastify.prisma.customer.findMany({
      orderBy: { created_at: 'desc' },
      take: 100, // Limit to 100 customers
      select: customerSelect,
    });
  },

  async getCustomerByUuid(uuid: string) {
    return fastify.prisma.customer.findUnique({
      where: { uuid },
      select: customerSelect,
    });
  },

  async createCustomer(data: { name: string; first_name: string; email: string; password: string }) {
    return fastify.prisma.customer.create({
      data,
      select: customerSelect,
    });
  },
  
});

export default fp(async (fastify, opts) => {
  fastify.decorate('customerService', createCustomerService(fastify));
});