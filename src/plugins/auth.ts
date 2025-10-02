import { type FastifyReply, type FastifyRequest, type FastifyPluginAsync } from 'fastify'
import fp from 'fastify-plugin'

const publicRoutes = {
  exact: ['/', '/health'],
  prefixes: ['/docs', '/documentation']
};

const isPublicRoute = (url: string) => {
  return publicRoutes.exact.includes(url) || 
         publicRoutes.prefixes.some(prefix => url.startsWith(prefix));
};

const authPlugin: FastifyPluginAsync = async (fastify, options) => {
  fastify.decorate(
    'verifyApiKey',
    async function (request: FastifyRequest, reply: FastifyReply) {
      try {
        if (!request.headers['x-api-key']) {
          fastify.log.info(request.headers)
          throw new Error('Missing x-api-key header')
        }

        if (request.headers['x-api-key'] !== process.env.API_KEY) {
          fastify.log.info(request.headers)
          throw new Error('Invalid x-api-key header')
        }
      } catch (error) {
        fastify.log.info(error)
        reply.code(401).send({ error: 'Unauthorized' })
      }
    },
  );

  fastify.addHook('preHandler', async (request, reply) => {
    if (isPublicRoute(request.url)) {
      return;
    }
    
    await fastify.verifyApiKey(request, reply);
  });
}

export default fp(authPlugin, {
  name: 'auth'
});