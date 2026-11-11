const DEVELOPMENT_CORS_ORIGINS = [
  'http://localhost:3000',
  'http://localhost:5173',
  'http://localhost:63436',
  'http://127.0.0.1:3000',
  'http://127.0.0.1:5173',
  'http://127.0.0.1:63436',
];

export function validateEnvironment(
  config: Record<string, unknown>,
): Record<string, unknown> {
  const databaseUrl = requiredString(config, 'DATABASE_URL');
  const accessSecret = requiredString(config, 'JWT_ACCESS_SECRET');
  const refreshSecret = requiredString(config, 'JWT_REFRESH_SECRET');
  const port = Number(config.PORT ?? 3001);

  let parsedDatabaseUrl: URL;
  try {
    parsedDatabaseUrl = new URL(databaseUrl);
  } catch {
    throw new Error('DATABASE_URL must be a valid PostgreSQL connection URL.');
  }
  if (!['postgres:', 'postgresql:'].includes(parsedDatabaseUrl.protocol)) {
    throw new Error('DATABASE_URL must use the PostgreSQL protocol.');
  }
  if (accessSecret.length < 32 || refreshSecret.length < 32) {
    throw new Error('JWT secrets must each contain at least 32 characters.');
  }
  if (accessSecret === refreshSecret) {
    throw new Error('JWT_ACCESS_SECRET and JWT_REFRESH_SECRET must be different.');
  }
  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error('PORT must be an integer between 1 and 65535.');
  }

  const configuredOrigins = config.CORS_ORIGINS;
  if (
    config.NODE_ENV === 'production' &&
    (typeof configuredOrigins !== 'string' || configuredOrigins.trim() === '')
  ) {
    throw new Error('CORS_ORIGINS must be configured in production.');
  }
  const corsOrigins = String(configuredOrigins ?? '')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);

  return {
    ...config,
    DATABASE_URL: databaseUrl,
    JWT_ACCESS_SECRET: accessSecret,
    JWT_REFRESH_SECRET: refreshSecret,
    PORT: port,
    CORS_ORIGINS:
      corsOrigins.length > 0
        ? corsOrigins.join(',')
        : DEVELOPMENT_CORS_ORIGINS.join(','),
  };
}

function requiredString(config: Record<string, unknown>, key: string): string {
  const value = config[key];
  if (typeof value !== 'string' || value.trim().length === 0) {
    throw new Error(`${key} must be configured.`);
  }
  return value.trim();
}

export function getCorsOrigins(configValue: string): string[] {
  return configValue
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);
}
