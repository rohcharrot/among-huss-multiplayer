FROM node:22-alpine
WORKDIR /app
COPY package.json server.js ./
RUN npm install --omit=dev
USER node
EXPOSE 8787
CMD ["node", "server.js"]
