FROM node:22-alpine
WORKDIR /app

RUN apk add --no-cache curl unzip

COPY package.json server.js ./
RUN npm install --omit=dev

# the version is in the link on purpose: when it changes, the build downloads the new game instead of using its cache
RUN mkdir -p /app/public/play && \
    curl -sSL --fail "https://github.com/rohcharrot/among-huss-multiplayer/releases/download/v1.2.0/among-huss-web.zip" -o /tmp/web.zip && \
    unzip -q /tmp/web.zip -d /app/public/play && \
    rm /tmp/web.zip && \
    chown -R node:node /app

USER node
EXPOSE 8787
CMD ["node", "server.js"]
