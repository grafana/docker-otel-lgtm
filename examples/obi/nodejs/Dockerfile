FROM node:26-alpine@sha256:469b7af34ee71964fd8bcf403bde015ef30415eda968e1f64ae6038c39a66c28

ENV NODE_ENV=production

WORKDIR /usr/src/app

COPY .npmrc ./
COPY package*.json ./
RUN npm ci --omit=dev

COPY --chown=node:node app.js .

# Run as the node user
USER 1000

EXPOSE 8084

CMD ["node", "app.js"]
