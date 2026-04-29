import pino from 'pino';

export interface LoggerOptions {
  service: string;
  level?: string;
  redactFields?: string[];
}

const DEFAULT_REDACT_FIELDS = ['password', 'token', 'secret', 'authorization', 'cookie', 'creditCard'];

export function createLogger(options: LoggerOptions) {
  const redactFields = options.redactFields ?? 
    (process.env.REDACT_FIELDS?.split(',') ?? DEFAULT_REDACT_FIELDS);

  const logger = pino({
    name: options.service,
    level: options.level ?? process.env.LOG_LEVEL ?? 'info',
    redact: {
      paths: redactFields.map(f => `*.${f}`),
      censor: '[REDACTED]'
    },
    formatters: {
      level: (label: string) => ({ level: label }),
    },
    mixin() {
      return {
        service: options.service,
        environment: process.env.NODE_ENV ?? 'development'
      };
    },
    timestamp: pino.stdTimeFunctions.isoTime,
  });

  return logger;
}

export function requestLogger(logger: ReturnType<typeof createLogger>) {
  return (req: any, res: any, next: any) => {
    const start = Date.now();
    const correlationId = req.headers['x-correlation-id'] ?? crypto.randomUUID();

    // Attach correlation ID to request for downstream use
    req.correlationId = correlationId;
    res.setHeader('x-correlation-id', correlationId);

    res.on('finish', () => {
      const duration = Date.now() - start;
      logger.info({
        correlationId,
        method: req.method,
        path: req.originalUrl,
        statusCode: res.statusCode,
        durationMs: duration,
        userAgent: req.headers['user-agent'],
      }, `${req.method} ${req.originalUrl} ${res.statusCode} ${duration}ms`);
    });

    next();
  };
}
