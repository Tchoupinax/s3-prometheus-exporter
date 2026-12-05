FROM node:26.13.1-alpine@sha256:6bd9ab43c0ec0190ca7b2d193906cb8b7edf6e7f4afa43ddeccd6452710bffb5 AS builder

WORKDIR /app

RUN npm i -g pnpm

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml /app/

RUN pnpm install --frozen-lockfile

COPY . .

RUN pnpm build

###

FROM node:26.13.1-alpine@sha256:6bd9ab43c0ec0190ca7b2d193906cb8b7edf6e7f4afa43ddeccd6452710bffb5

LABEL MAINTAINER="Tchoupinax <corentinfiloche@hotmail.fr>"

WORKDIR /app

RUN adduser --system --uid 1001 s3-prometheus-exporter && \
    addgroup --system --gid 1001 s3-prometheus-exporter

RUN npm i -g pnpm

COPY --chown=node:node package.json pnpm-lock.yaml pnpm-workspace.yaml /app/

RUN pnpm install --production --frozen-lockfile
RUN mkdir src

COPY --chown=node:node --from=builder /app/dist src/
COPY --chown=node:node  config config

USER s3-prometheus-exporter

CMD ["node", "src/index.mjs"]
