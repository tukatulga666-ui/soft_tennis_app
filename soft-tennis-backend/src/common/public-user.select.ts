import type { Prisma } from '@prisma/client';

export const publicUserSelect = {
  id: true,
  name: true,
  gender: true,
} satisfies Prisma.UserSelect;
