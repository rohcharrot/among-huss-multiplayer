FROM node:22-alpine
WORKDIR /app

RUN apk add --no-cache curl unzip

COPY package.json server.js ./
RUN npm install --omit=dev

# changes with every release, so the build downloads the new game instead of reusing its cache
ARG GAME_VERSION=v1.2.0
RUN mkdir -p /app/public/play && \
    REPO="rohcharrot/among-huss-multiplayer" && \
    curl -sSL --fail "https://github.com/${REPO}/releases/latest/download/among-huss-web.zip" -o /tmp/web.zip && \
    unzip -q /tmp/web.zip -d /app/public/play && \
    rm /tmp/web.zip && \
    chown -R node:node /app

USER node
EXPOSE 8787
CMD ["node", "server.js"]
