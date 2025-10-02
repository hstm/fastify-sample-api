import fp from 'fastify-plugin'
import SwaggerUI from '@fastify/swagger-ui'
import Swagger from '@fastify/swagger'
import { type FastifyPluginAsync } from 'fastify'
import Package from '../../package.json' with { type: 'json' };

const pkg = Package

const swaggerPlugin: FastifyPluginAsync = async (fastify, opts) => {
  await fastify.register(Swagger, {
    openapi: {
      info: {
        title: 'Shop API',
        description: pkg.description,
        version: '0.1.0',
      },
      servers: [
        {
          url: `http://localhost:${process.env.PORT || 3000}`,
        },
      ],
      tags: [
        {
          name: 'Customer API',
          description: 'Customer related endpoints',
        },
      ],
      components: {
        securitySchemes: {
          apiKey: {
            type: 'apiKey',
            name: 'x-api-key',
            in: 'header',
          },
        },
      },
      security: [{ apiKey: [] }],
      // if not globally applied, add to each route like:
      // schema: {
      //   security: [{ apiKey: [] }],
      // ... rest of your schema
    },
    // hideUntagged: true,
  })

  if (process.env.NODE_ENV === 'development') {
    await fastify.register(SwaggerUI, {
      routePrefix: '/docs',
      uiConfig: {
        docExpansion: 'full',
        deepLinking: false,
      },
    })
  }
}

export default fp(swaggerPlugin, {
  name: 'swagger-plugin'
});