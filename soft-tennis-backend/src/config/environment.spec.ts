import { getCorsOrigins, validateEnvironment } from './environment';

describe('environment configuration', () => {
  const validConfig = {
    DATABASE_URL: 'postgresql://tester:tester@localhost:5432/soft_tennis',
    JWT_ACCESS_SECRET: 'a'.repeat(48),
    JWT_REFRESH_SECRET: 'b'.repeat(48),
  };

  it('requires distinct strong access and refresh secrets', () => {
    expect(() => validateEnvironment(validConfig)).not.toThrow();
    expect(() =>
      validateEnvironment({ ...validConfig, JWT_ACCESS_SECRET: 'short' }),
    ).toThrow('JWT secrets must each contain at least 32 characters.');
    expect(() =>
      validateEnvironment({
        ...validConfig,
        JWT_REFRESH_SECRET: validConfig.JWT_ACCESS_SECRET,
      }),
    ).toThrow('must be different');
  });

  it('rejects missing database and invalid port configuration', () => {
    const { DATABASE_URL: _databaseUrl, ...withoutDatabase } = validConfig;
    expect(() => validateEnvironment(withoutDatabase)).toThrow(
      'DATABASE_URL must be configured.',
    );
    expect(() =>
      validateEnvironment({ ...validConfig, PORT: '70000' }),
    ).toThrow('PORT must be an integer');
  });

  it('uses only configured CORS origins when provided', () => {
    const result = validateEnvironment({
      ...validConfig,
      CORS_ORIGINS: 'https://app.example.mn, https://admin.example.mn ',
    });

    expect(getCorsOrigins(result.CORS_ORIGINS as string)).toEqual([
      'https://app.example.mn',
      'https://admin.example.mn',
    ]);
  });
});
