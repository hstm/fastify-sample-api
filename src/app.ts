import Fastify, { fastify, FastifyInstance } from 'fastify';

// Import plugins
import sensible from '@fastify/sensible';
import cors from '@fastify/cors';
import helmet from '@fastify/helmet';
import rateLimit from '@fastify/rate-limit';
import AutoLoad from '@fastify/autoload'
import auth from '@fastify/auth'
import envToLogger from './utils/logger.js'
import 'dotenv/config';
import authPlugin from './plugins/auth.js'
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

export const buildApp = async (opts = {}): Promise<FastifyInstance> => {

  const environment = (process.env.NODE_ENV as 'development' | 'production' | 'test') || 'development';

  const app = Fastify({
    logger: envToLogger[environment] ?? true,
    ...opts
  });

  // Register basic plugins
  await app.register(sensible);
  console.log('CORS origin:', process.env.NODE_ENV === 'development' ? 'true (all origins)' : 'false (same origin only)');
  await app.register(cors, {
    origin: process.env.NODE_ENV === 'development' ? true : false,
    credentials: false,
  });
  if (process.env.NODE_ENV === 'production') {
    await app.register(helmet, {
      contentSecurityPolicy: false  // Disable CSP for API-only servers
    });
  }
  await app.register(rateLimit, {
    max: 100,
    timeWindow: '1 minute'
  });

  await app.register(auth);
  await app.register(authPlugin)

  // Auto-load plugins
  await app.register(AutoLoad, {
    dir: join(__dirname, '.', 'plugins'),
    dirNameRoutePrefix: false,
    ignorePattern: /.*(no-load|auth)\.(js|ts)$/,
    indexPattern: /^no$/i,
    options: Object.assign({}, opts),
  });

  // Auto-load routes
  await app.register(AutoLoad, {
    dir: join(__dirname, 'routes'),
    indexPattern: /.*routes(\.js|\.cjs|\.ts)$/i,
    autoHooksPattern: /.*hooks(\.js|\.cjs|\.ts)$/i,
    autoHooks: true,
    routeParams: true,
    cascadeHooks: true,
    options: Object.assign({}, opts),
  });

  // Root route
  app.get('/', async (request, reply) => {
    try {
      return { 
        message: 'Hello Fastify with TypeScript!',
        version: '1.0.0',
      };
    } catch (error) {
      console.error('Error fetching customers:', error);
      reply.code(500).send({ error: 'Failed to fetch customers' });
    }
  });

  if (process.env.NODE_ENV === 'development') {
    console.log('CURRENT ROUTES:')
    console.log(app.printRoutes())
  }

  return app;
};