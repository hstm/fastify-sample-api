  const envToLogger = {
    development: {
      level: process.env.LOG_LEVEL || 'debug',
      transport: {
        target: 'pino-pretty',
        options: {
          colorize: true,
          translateTime: 'HH:MM:ss Z',
          ignore: 'pid,hostname',
        },
      },
    },
    production: {
      level: process.env.LOG_LEVEL || 'info',
    },
    test: {
      level: process.env.LOG_LEVEL || 'silent'
    },
  }

  export default envToLogger;