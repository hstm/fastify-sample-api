// Health check route
import type { FastifyInstance } from 'fastify';

export default async function (fastify: FastifyInstance, opts: any) {
  fastify.get('/', {
    schema: {
      tags: ['System'],
      summary: 'Health check',
      description: 'Checks the health of the system',
    },
  }, async (request, reply) => {
    try {
        await fastify.prisma.$queryRaw`SELECT 1`; // check database connection
	    reply.send({
            status: 'OK',
            timestamp: new Date().toISOString(),
            uptime: process.uptime(),
        });
    } catch (error) {
      fastify.log.error(error as Error, 'Database connection failed');
      reply.code(500).send({status: 'Database connection failed'});
    }
  });
}