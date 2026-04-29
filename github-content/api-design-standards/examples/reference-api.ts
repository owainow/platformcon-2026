import express from 'express';
import { correlationIdMiddleware, errorHandlerMiddleware, successResponse, paginatedResponse } from './response-helpers';

/**
 * Example API that follows the org's API Design Standards.
 * This is a reference implementation — copy/adapt for your own services.
 */

const app = express();
app.use(express.json());
app.use(correlationIdMiddleware);

// GET /api/v1/users — list with pagination
app.get('/api/v1/users', (req, res) => {
  const page = parseInt(req.query.page as string) || 1;
  const pageSize = Math.min(parseInt(req.query.pageSize as string) || 20, 100);

  // Example data
  const allUsers = [
    { id: 'usr-001', name: 'Alice Johnson', email: 'alice@company.com', role: 'developer', createdAt: '2025-01-15T10:30:00Z' },
    { id: 'usr-002', name: 'Bob Smith', email: 'bob@company.com', role: 'admin', createdAt: '2025-02-20T14:00:00Z' },
    { id: 'usr-003', name: 'Carol Davis', email: 'carol@company.com', role: 'developer', createdAt: '2025-03-10T09:15:00Z' },
  ];

  const start = (page - 1) * pageSize;
  const pagedUsers = allUsers.slice(start, start + pageSize);

  res.json(paginatedResponse(pagedUsers, page, pageSize, allUsers.length));
});

// GET /api/v1/users/:id — single resource
app.get('/api/v1/users/:id', (req, res) => {
  const user = {
    id: req.params.id,
    name: 'Alice Johnson',
    email: 'alice@company.com',
    role: 'developer',
    createdAt: '2025-01-15T10:30:00Z',
  };
  res.json(successResponse(user));
});

// POST /api/v1/users — create with Location header
app.post('/api/v1/users', (req, res) => {
  const newId = `usr-${Date.now()}`;
  const user = { id: newId, ...req.body, createdAt: new Date().toISOString() };

  res
    .status(201)
    .header('Location', `/api/v1/users/${newId}`)
    .json(successResponse(user));
});

// Error handler — must be last
app.use(errorHandlerMiddleware);

export default app;
