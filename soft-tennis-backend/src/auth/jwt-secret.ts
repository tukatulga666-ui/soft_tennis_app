export function getJwtSecret(): string {
  const secret = process.env.JWT_ACCESS_SECRET;
  if (!secret || secret.length < 32) {
    throw new Error(
      'JWT_ACCESS_SECRET must be configured with at least 32 characters.',
    );
  }
  return secret;
}
