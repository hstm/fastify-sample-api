import type { FastifyInstance, FastifyRequest, FastifyReply } from 'fastify';

// Type definitions for route parameters and queries
interface GetOrderByUuidParams {
  uuid: string;
}

interface GetOrdersByCustomerIdParams {
  customer_no: string;
}

export default async function orderRoutes(fastify: FastifyInstance) {
  // GET / - Get all orders
  fastify.get('/', {
    schema: {
      tags: ['Order'],
      summary: 'Get all orders',
      description: 'Retrieves a list of all orders in the system with their basic information',
    },
  },async (request: FastifyRequest, reply: FastifyReply) => {
    try {
      const orders = await fastify.orderService.getAllOrders();
      return reply.send(orders);
    } catch (error) {
      fastify.log.error(error);
      return reply.status(500).send({ error: 'Failed to fetch orders' });
    }
  });

  // GET /orders/:uuid - Get a specific order by UUID
  fastify.get<{ Params: GetOrderByUuidParams }>(
    '/:uuid', {
        schema: {
            tags: ['Order'],
            summary: 'Get an order by UUID',
            description: 'Retrieves an order by its unique identifier (UUID)',
        },
    },
    async (request: FastifyRequest<{ Params: GetOrderByUuidParams }>, reply: FastifyReply) => {
      try {
        const { uuid } = request.params;
        const order = await fastify.orderService.getOrderByUuid(uuid);
        
        if (!order) {
          return reply.status(404).send({ error: 'Order not found' });
        }
        return reply.send(order);
      } catch (error) {
        fastify.log.error(error);
        return reply.status(500).send({ error: 'Failed to fetch order' });
      }
    }
  );
}