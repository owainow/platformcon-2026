export type CircuitState = 'closed' | 'open' | 'half-open';

export interface CircuitBreakerOptions {
  name: string;
  failureThreshold?: number;
  cooldownMs?: number;
  timeoutMs?: number;
  maxRetries?: number;
  retryBackoff?: 'exponential' | 'linear';
  onStateChange?: (from: CircuitState, to: CircuitState, stats: CircuitStats) => void;
}

export interface CircuitStats {
  name: string;
  state: CircuitState;
  failureCount: number;
  successCount: number;
  lastFailure?: Date;
  lastSuccess?: Date;
}

export interface ExecuteOptions<T> {
  fallback?: () => T | Promise<T>;
}

export function createCircuitBreaker(options: CircuitBreakerOptions) {
  const config = {
    failureThreshold: options.failureThreshold ?? 5,
    cooldownMs: options.cooldownMs ?? 30_000,
    timeoutMs: options.timeoutMs ?? 5_000,
    maxRetries: options.maxRetries ?? 3,
    retryBackoff: options.retryBackoff ?? 'exponential' as const,
  };

  let state: CircuitState = 'closed';
  let failureCount = 0;
  let successCount = 0;
  let lastFailure: Date | undefined;
  let lastSuccess: Date | undefined;
  let openedAt: Date | undefined;

  function getStats(): CircuitStats {
    return { name: options.name, state, failureCount, successCount, lastFailure, lastSuccess };
  }

  function transition(newState: CircuitState) {
    const oldState = state;
    state = newState;
    if (newState === 'open') openedAt = new Date();
    options.onStateChange?.(oldState, newState, getStats());
  }

  function getRetryDelay(attempt: number): number {
    const baseMs = 100;
    if (config.retryBackoff === 'exponential') {
      return baseMs * Math.pow(2, attempt);
    }
    return baseMs * (attempt + 1);
  }

  async function executeWithTimeout<T>(fn: () => T | Promise<T>): Promise<T> {
    return Promise.race([
      Promise.resolve(fn()),
      new Promise<never>((_, reject) =>
        setTimeout(() => reject(new Error(`Timeout after ${config.timeoutMs}ms`)), config.timeoutMs)
      ),
    ]);
  }

  async function execute<T>(fn: () => T | Promise<T>, opts?: ExecuteOptions<T>): Promise<T> {
    // If open, check if cooldown has elapsed
    if (state === 'open') {
      const elapsed = Date.now() - (openedAt?.getTime() ?? 0);
      if (elapsed >= config.cooldownMs) {
        transition('half-open');
      } else {
        if (opts?.fallback) return opts.fallback();
        throw new Error(`Circuit ${options.name} is OPEN. Retry after ${config.cooldownMs - elapsed}ms.`);
      }
    }

    // In half-open: allow one probe request
    if (state === 'half-open') {
      try {
        const result = await executeWithTimeout(fn);
        successCount++;
        lastSuccess = new Date();
        failureCount = 0;
        transition('closed');
        return result;
      } catch (err) {
        failureCount++;
        lastFailure = new Date();
        transition('open');
        if (opts?.fallback) return opts.fallback();
        throw err;
      }
    }

    // Closed state: normal operation with retries
    let lastError: Error | undefined;
    for (let attempt = 0; attempt <= config.maxRetries; attempt++) {
      try {
        const result = await executeWithTimeout(fn);
        successCount++;
        lastSuccess = new Date();
        return result;
      } catch (err) {
        lastError = err instanceof Error ? err : new Error(String(err));
        if (attempt < config.maxRetries) {
          await new Promise(r => setTimeout(r, getRetryDelay(attempt)));
        }
      }
    }

    // All retries exhausted — count as failure
    failureCount++;
    lastFailure = new Date();

    if (failureCount >= config.failureThreshold) {
      transition('open');
    }

    if (opts?.fallback) return opts.fallback();
    throw lastError;
  }

  return { execute, getStats, get state() { return state; } };
}
