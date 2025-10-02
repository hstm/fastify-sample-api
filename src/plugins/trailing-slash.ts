// plugins/trailing-slash.ts
import type { FastifyPluginAsync } from 'fastify';
import fp from 'fastify-plugin';

const trailingSlashPlugin: FastifyPluginAsync = async (fastify, options) => {
  
  fastify.addHook('preParsing', async (request, reply) => {
    const url = request.raw.url;
    
    // Skip if URL doesn't end with trailing slash or is root
    if (!url || !url.endsWith('/') || url === '/') {
      return;
    }
    
    // Remove trailing slash internally (no redirect)
    request.raw.url = url.slice(0, -1);
    
    fastify.log.debug(`Normalized ${url} → ${request.raw.url}`);
  });
};

export default fp(trailingSlashPlugin, {
  name: 'trailing-slash-handler'
});