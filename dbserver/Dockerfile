FROM oven/bun:debian

RUN apt-get update && apt-get install -y curl ca-certificates tmux

COPY pre.sh ./
RUN ./pre.sh

COPY ngrok.yaml /root/.config/ngrok/ngrok.yml


WORKDIR /MT5_BRIDGE

COPY package.json ./
COPY bun.lock ./
COPY src/index.ts src/

RUN bun install

COPY start.sh ./
CMD ["./start.sh"]



