import type { FastifyPluginAsync, FastifyRequest, FastifyReply } from 'fastify';

// Type definitions for route parameters and queries
interface GetOrderByUuidParams {
  uuid: string;
}

interface GetOrdersByCustomerIdParams {
  uuid: string;
}

const customerRoutes: FastifyPluginAsync = async (fastify, options) => {
  // GET all customers
fastify.get('/', {
  schema: {
    tags: ['Customer'],
    summary: 'Get all customers',
    description: 'Retrieves a list of all customers in the system with their basic information',
    response: {
      200: {
        description: 'List of customers retrieved successfully',
        type: 'object',
        properties: {
          customers: {
            type: 'array',
            items: {
              type: 'object',
              properties: {
                id: { type: 'string' },
                uuid: { type: 'string', format: 'uuid' },
                name: { type: 'string' },
                first_name: { type: 'string' },
                email: { type: 'string', format: 'email' }
              }
            }
          }
        }
      },
      500: {
        description: 'Internal server error',
        type: 'object',
        properties: {
          error: { type: 'string' }
        }
      }
    }
  },
}, async (request, reply) => {
  try {
    const customers = await fastify.customerService.getAllCustomers();
    return { customers };
  } catch (error) {
    fastify.log.error(error as Error, 'Error fetching customers');
    reply.code(500).send({ error: 'Failed to fetch customers' });
  }
});

// GET customer by UUID
fastify.get<{ Params: { uuid: string } }>('/:uuid', {
  schema: {
    tags: ['Customer'],
    summary: 'Get a customer by UUID',
    description: 'Retrieves a customer by their unique identifier (UUID)',
    params: {
      type: 'object',
      required: ['uuid'],
      properties: {
        uuid: { 
          type: 'string', 
          format: 'uuid',
          description: 'Customer unique identifier'
        }
      }
    },
    response: {
      200: {
        description: 'Customer retrieved successfully',
        type: 'object',
        properties: {
          customer: {
            type: 'object',
            properties: {
              id: { type: 'string' },
              uuid: { type: 'string', format: 'uuid' },
              name: { type: 'string' },
              first_name: { type: 'string' },
              email: { type: 'string', format: 'email' }
            }
          }
        }
      },
      404: {
        description: 'Customer not found',
        type: 'object',
        properties: {
          error: { type: 'string' }
        }
      },
      500: {
        description: 'Internal server error',
        type: 'object',
        properties: {
          error: { type: 'string' }
        }
      }
    }
  },
}, async (request, reply) => {
  try {
    const { uuid } = request.params;
    const customer = await fastify.customerService.getCustomerByUuid(uuid);
    
    if (!customer) {
      reply.code(404).send({ error: 'Customer not found' });
      return;
    }
    
    return { customer };
  } catch (error) {
    fastify.log.error(error as Error, 'Error fetching customer');
    reply.code(500).send({ error: 'Failed to fetch customer' });
  }
});

// GET /:uuid/orders - Get all orders for a specific customer
fastify.get<{ Params: GetOrdersByCustomerIdParams }>(
  '/:uuid/orders',
  {
    schema: {
      tags: ['Customer'],
      summary: 'Get all orders for a specific customer',
      description: 'Retrieves all orders for a specific customer by their unique identifier (UUID)',
      params: {
        type: 'object',
        required: ['uuid'],
        properties: {
          uuid: { 
            type: 'string', 
            format: 'uuid',
            description: 'Customer unique identifier'
          }
        }
      },
      response: {
        200: {
          description: 'Customer orders retrieved successfully',
          type: 'array',
          items: {
            type: 'object',
            properties: {
              id: { type: 'string' },
              uuid: { type: 'string', format: 'uuid' },
              customer_uuid: { type: 'string', format: 'uuid' },
              order_date: { type: 'string', format: 'date-time' },
              status: { type: 'string' },
              total_amount: { type: 'number' }
            }
          }
        },
        400: {
          description: 'Invalid customer UUID',
          type: 'object',
          properties: {
            error: { type: 'string' }
          }
        },
        500: {
          description: 'Internal server error',
          type: 'object',
          properties: {
            error: { type: 'string' }
          }
        }
      }
    }
  },
  async (request: FastifyRequest<{ Params: GetOrdersByCustomerIdParams }>, reply: FastifyReply) => {
    try {
      const customer_uuid = request.params.uuid;

      if (!customer_uuid) {
        return reply.status(400).send({ error: 'Invalid customer UUID' });
      }
      
      const orders = await fastify.orderService.getOrdersByCustomerId(customer_uuid);
      return reply.send(orders);
    } catch (error) {
      fastify.log.error(error);
      return reply.status(500).send({ error: 'Failed to fetch customer orders' });
    }
  }
);

  // POST new customer
  fastify.post<{ Body: { name: string; first_name: string; email: string } }>('/', {
    schema: {
      tags: ['Customer'],
      summary: 'Create a new customer',
      description: 'Creates a new customer in the database',
      body: {
        type: 'object',
        required: ['name', 'first_name', 'email'],
        properties: {
          name: { type: 'string' },
          first_name: { type: 'string' },
          email: { type: 'string', format: 'email' }
        }
      },
      response: {
        201: {
          description: 'Customer created successfully',
          type: 'object',
          properties: {
            customer: {
              type: 'object',
              properties: {
                id: { type: 'string' },
                name: { type: 'string' },
                first_name: { type: 'string' },
                email: { type: 'string' }
              }
            }
          }
        },
        500: {
          description: 'Internal server error',
          type: 'object',
          properties: {
            error: { type: 'string' }
          }
        }
      }
    }
  }, async (request, reply) => {
    try {
      const { name, first_name, email } = request.body;
      const customer = await fastify.customerService.createCustomer({ name, first_name, email, password: 'defaultPassword' });
      
      reply.code(201).send({ customer });
    } catch (error) {
      fastify.log.error(error as Error, 'Error creating customer');
      reply.code(500).send({ error: 'Failed to create customer' });
    }
  });
};

export default customerRoutes;