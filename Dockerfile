# images subidas a:
#    https://github.com/users/elfocl/packages/container/package/tarea-final
#    https://hub.docker.com/r/mpavez1975/tarea-final
#
# Constructor
FROM node:24 AS construccion
WORKDIR /usr/app

RUN corepack enable
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
 
RUN pnpm install --frozen-lockfile

COPY nest-cli.json tsconfig*.json ./
COPY src ./src

COPY nest-cli.json tsconfig*.json ./
COPY src ./src
COPY test ./test

RUN pnpm build


# Dependencias de Produccion
FROM node:24 AS dependencias-produccion

WORKDIR /usr/app

RUN corepack enable

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

RUN pnpm install --prod --frozen-lockfile


# Imagen final
FROM node:24-alpine AS runner

WORKDIR /usr/app

COPY --from=construccion /usr/app/package.json ./
COPY --from=construccion /usr/app/dist ./dist
COPY --from=dependencias-produccion /usr/app/node_modules ./node_modules

USER node

# le digo a la imagen cual es el comando que debe ejecutar
# al iniciar el contenedor.
CMD ["node", "dist/main.js"]