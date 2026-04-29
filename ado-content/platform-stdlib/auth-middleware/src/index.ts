import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import jwksClient from 'jwks-rsa';

export interface AuthOptions {
  tenantId: string;
  clientId: string;
  requiredScopes?: string[];
  allowedTenants?: string[];
}

export interface AuthenticatedUser {
  oid: string;
  name: string;
  email: string;
  roles: string[];
  tenantId: string;
  scopes: string[];
}

declare global {
  namespace Express {
    interface Request {
      user?: AuthenticatedUser;
    }
  }
}

export function validateToken(options: AuthOptions) {
  const client = jwksClient({
    jwksUri: `https://login.microsoftonline.com/${options.tenantId}/discovery/v2.0/keys`,
    cache: true,
    rateLimit: true,
  });

  function getSigningKey(header: jwt.JwtHeader): Promise<string> {
    return new Promise((resolve, reject) => {
      client.getSigningKey(header.kid, (err, key) => {
        if (err) return reject(err);
        resolve(key!.getPublicKey());
      });
    });
  }

  return async (req: Request, res: Response, next: NextFunction) => {
    const authHeader = req.headers.authorization;
    if (!authHeader?.startsWith('Bearer ')) {
      return res.status(401).json({
        error: {
          code: 'MISSING_TOKEN',
          message: 'Authorization header with Bearer token is required',
          correlationId: req.headers['x-correlation-id'] ?? 'unknown',
        },
      });
    }

    const token = authHeader.slice(7);

    try {
      const decoded = jwt.decode(token, { complete: true });
      if (!decoded) throw new Error('Invalid token format');

      const signingKey = await getSigningKey(decoded.header);

      const verified = jwt.verify(token, signingKey, {
        audience: options.clientId,
        issuer: `https://login.microsoftonline.com/${options.tenantId}/v2.0`,
        algorithms: ['RS256'],
      }) as jwt.JwtPayload;

      // Check additional tenants for multi-tenant apps
      if (options.allowedTenants?.length) {
        const tokenTenant = verified.tid;
        const allAllowed = [options.tenantId, ...options.allowedTenants];
        if (!allAllowed.includes(tokenTenant)) {
          throw new Error('Tenant not allowed');
        }
      }

      // Check required scopes
      if (options.requiredScopes?.length) {
        const tokenScopes = (verified.scp ?? '').split(' ');
        const hasScope = options.requiredScopes.some(s => tokenScopes.includes(s));
        if (!hasScope) throw new Error('Insufficient scope');
      }

      req.user = {
        oid: verified.oid,
        name: verified.name ?? '',
        email: verified.upn ?? verified.preferred_username ?? '',
        roles: verified.roles ?? [],
        tenantId: verified.tid,
        scopes: (verified.scp ?? '').split(' '),
      };

      next();
    } catch (err) {
      return res.status(401).json({
        error: {
          code: 'INVALID_TOKEN',
          message: 'Token validation failed',
          correlationId: req.headers['x-correlation-id'] ?? 'unknown',
        },
      });
    }
  };
}

export function requireRoles(roles: string[]) {
  return (req: Request, res: Response, next: NextFunction) => {
    if (!req.user) {
      return res.status(401).json({
        error: { code: 'MISSING_TOKEN', message: 'Authentication required' },
      });
    }

    const hasRole = roles.some(role => req.user!.roles.includes(role));
    if (!hasRole) {
      return res.status(403).json({
        error: {
          code: 'INSUFFICIENT_ROLE',
          message: `One of these roles is required: ${roles.join(', ')}`,
          correlationId: req.headers['x-correlation-id'] ?? 'unknown',
        },
      });
    }

    next();
  };
}
