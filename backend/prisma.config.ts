import { existsSync } from 'node:fs';
import { defineConfig, env } from 'prisma/config';

// Hors Docker, les variables viennent du fichier .env à la racine du dépôt.
// Dans le conteneur, Docker Compose fournit DATABASE_URL directement.
if (existsSync('../.env')) {
  process.loadEnvFile('../.env');
}

export default defineConfig({
  schema: 'prisma/schema.prisma',
  migrations: {
    path: 'prisma/migrations',
    seed: 'tsx prisma/seed.ts',
  },
  datasource: {
    url: env('DATABASE_URL'),
  },
});
