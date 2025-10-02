export interface User {
  id: number;
  name: string;
  email: string;
  createdAt?: Date;
}

export interface CreateUserBody {
  name: string;
  email: string;
}

export interface Database {
  users: User[];
}

// Extend Fastify's type definitions
declare module 'fastify' {
  interface FastifyInstance {
    db: Database;
  }
}