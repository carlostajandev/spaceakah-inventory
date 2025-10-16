#!/bin/bash

echo "🚀 Iniciando configuración del proyecto SpaceAkah Inventory..."

# =========================
# 1. Instalar dependencias
# =========================
echo "📦 Instalando dependencias necesarias..."
npm install @nestjs/config @nestjs/typeorm typeorm pg class-validator class-transformer nest-router
npm install --save-dev nodemon ts-node tsconfig-paths

# =========================
# 2. Crear estructura carpetas
# =========================
echo "📂 Creando estructura de carpetas..."
mkdir -p src/{config,shared/utils,modules/{auth/{application,domain,infrastructure,dto},products/{application,domain,infrastructure,dto,mappers},reports}}

# =========================
# 3. Archivos base
# =========================
echo "📝 Creando archivos base..."

# routes.ts
cat <<EOL > src/routes.ts
import { Routes } from 'nest-router';
import { AuthModule } from './modules/auth/auth.module';
import { ProductsModule } from './modules/products/products.module';
import { ReportsModule } from './modules/reports/reports.module';

export const routes: Routes = [
  {
    path: '/api',
    children: [
      { path: '/auth', module: AuthModule },
      { path: '/products', module: ProductsModule },
      { path: '/reports', module: ReportsModule },
    ],
  },
];
EOL

# database.config.ts
cat <<EOL > src/config/database.config.ts
import { TypeOrmModuleOptions } from '@nestjs/typeorm';

export const databaseConfig = (): TypeOrmModuleOptions => ({
  type: 'postgres',
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT),
  username: process.env.DB_USER,
  password: process.env.DB_PASS,
  database: process.env.DB_NAME,
  autoLoadEntities: true,
  synchronize: true, // ⚠️ Solo en desarrollo
});
EOL

# .env
cat <<EOL > .env
DB_HOST=postgres
DB_PORT=5432
DB_USER=postgres
DB_PASS=postgres
DB_NAME=inventorydb
EOL

# docker-compose.yml
cat <<EOL > docker-compose.yml
version: '3.8'
services:
  postgres:
    image: postgres:15
    container_name: spaceakah_postgres
    restart: always
    environment:
      POSTGRES_USER: \${DB_USER}
      POSTGRES_PASSWORD: \${DB_PASS}
      POSTGRES_DB: \${DB_NAME}
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data

  pgadmin:
    image: dpage/pgadmin4
    container_name: spaceakah_pgadmin
    restart: always
    environment:
      PGADMIN_DEFAULT_EMAIL: admin@admin.com
      PGADMIN_DEFAULT_PASSWORD: admin
    ports:
      - "5050:80"

volumes:
  postgres_data:
EOL

# =========================
# 4. Config Nodemon en package.json
# =========================
echo "⚙️ Configurando script de desarrollo con nodemon..."
npx json -I -f package.json -e 'this.scripts["start:dev"]="nodemon --watch src --exec ts-node -r tsconfig-paths/register src/main.ts"'

echo "✅ Configuración completada con éxito."
echo "👉 Ahora ejecuta:"
echo "   docker-compose up -d   # Para levantar Postgres y PgAdmin"
echo "   npm run start:dev       # Para correr NestJS en modo desarrollo"
