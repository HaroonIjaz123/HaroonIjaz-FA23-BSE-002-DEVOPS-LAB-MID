# Stage 1: build the React front end
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY index.html vite.config.js ./
COPY src ./src
RUN npm run build

# Stage 2: runtime image (also used to run the tests)
FROM node:22-alpine
WORKDIR /app
ENV DATA_DIR=/data PORT=5000
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY server.js ./
COPY src ./src
COPY scripts ./scripts
COPY test ./test
COPY --from=build /app/dist ./dist
RUN mkdir -p /data /app/reports \
    && chown node:node /data /app/reports
USER node
EXPOSE 5000
CMD ["node", "server.js"]
