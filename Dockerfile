FROM node:26.14.0-alpine@sha256:454d0b047f8c94058fee4e5c4c05c6ff84eb61989321c334cbb6f343f295a9eb AS builder

WORKDIR /app

RUN npm i -g pnpm

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml /app/

RUN pnpm install --frozen-lockfile

COPY . .

RUN pnpm build

###

FROM node:26.14.0-alpine@sha256:454d0b047f8c94058fee4e5c4c05c6ff84eb61989321c334cbb6f343f295a9eb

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
