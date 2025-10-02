// plugins/prisma.ts
import type { FastifyPluginAsync } from 'fastify';
import { PrismaClient } from '@prisma/client';
import fp from 'fastify-plugin';

const prismaPlugin: FastifyPluginAsync = async (fastify, options) => {
  // Create Prisma client instance
  const prisma = new PrismaClient({
    log: process.env.NODE_ENV === 'development' 
    ? ['query', 'info', 'warn', 'error'] 
    : ['warn', 'error'], // no queries in production
  });

  // Test the connection
  try {
    await prisma.$connect();
    fastify.log.info('Successfully connected to database');
  } catch (error) {
    fastify.log.error(error as Error, 'Failed to connect to database');
    throw error;
  }

  // Decorate Fastify instance with Prisma client
  fastify.decorate('prisma', prisma);

  // Add hook to close Prisma connection when Fastify closes
  fastify.addHook('onClose', async (instance) => {
    await instance.prisma.$disconnect();
    instance.log.info('Prisma connection closed');
  });
};

// Export as a plugin
export default fp(prismaPlugin, {
  name: 'prisma',
});