import { Request, Response, NextFunction } from 'express';
import { v4 as uuidv4 } from 'uuid';

/**
 * Standard API response wrapper following org API design standards.
 * See: https://github.com/owainow/api-design-standards
 */

export interface ApiResponse<T> {
  data: T;
  meta?: {
    page?: number;
    pageSize?: number;
    totalCount?: number;
    totalPages?: number;
  };
}

export interface ApiError {
  error: {
    code: string;
    message: string;
    target?: string;
    details?: Array<{ code: string; message: string; target?: string }>;
    correlationId: string;
  };
}

export function successResponse<T>(data: T, meta?: ApiResponse<T>['meta']): ApiResponse<T> {
  return { data, ...(meta && { meta }) };
}

export function paginatedResponse<T>(
  data: T[],
  page: number,
  pageSize: number,
  totalCount: number
): ApiResponse<T[]> {
  return {
    data,
    meta: {
      page,
      pageSize,
      totalCount,
      totalPages: Math.ceil(totalCount / pageSize),
    },
  };
}

export function errorResponse(
  code: string,
  message: string,
  correlationId: string,
  details?: ApiError['error']['details']
): ApiError {
  return {
    error: {
      code,
      message,
      correlationId,
      ...(details && { details }),
    },
  };
}

/**
 * Middleware to add x-correlation-id to all requests/responses.
 * If the request includes one, it's carried through; otherwise a new one is generated.
 */
export function correlationIdMiddleware(req: Request, res: Response, next: NextFunction): void {
  const correlationId = (req.headers['x-correlation-id'] as string) || uuidv4();
  req.headers['x-correlation-id'] = correlationId;
  res.setHeader('x-correlation-id', correlationId);
  next();
}

/**
 * Standard error handler middleware.
 * Maps known errors to org-standard error format (RFC 7807-inspired).
 */
export function errorHandlerMiddleware(err: Error & { statusCode?: number; code?: string }, req: Request, res: Response, _next: NextFunction): void {
  const correlationId = (req.headers['x-correlation-id'] as string) || 'unknown';
  const statusCode = err.statusCode || 500;
  const code = err.code || 'INTERNAL_ERROR';

  res.status(statusCode).json(
    errorResponse(code, err.message, correlationId)
  );
}
