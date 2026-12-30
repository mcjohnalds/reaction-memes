FROM node:26.15.1-slim

RUN apt-get update \
  && apt-get install -y --no-install-recommends libgomp1 libatomic1 \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# Reuse the model we have already downloaded. Speeds up docker build
# dramatically.
COPY node_modules/@huggingface/transformers/.cache \
  ./node_modules/@huggingface/transformers/.cache

COPY --chown=node:node data ./data
COPY static ./static
COPY src ./src
COPY bin ./bin

USER node
ENV PORT=8080
EXPOSE 8080
CMD ["node", "--disable-warning=ExperimentalWarning", "bin/server.mjs"]
