FROM node:22-alpine

WORKDIR /app

# 仅拷贝运行所需的静态资产与服务端代码
COPY index.html manifest.webmanifest sw.js sync.js ./
COPY icons ./icons
COPY shared ./shared
COPY vendor ./vendor
COPY server/package.json server/node-server.js ./server/
COPY server/core ./server/core
COPY server/adapters ./server/adapters

# 持久化数据目录（SQLite 数据库与访问日志）
RUN mkdir -p /app/server/data && chown -R node:node /app/server/data

USER node

ENV NODE_ENV=production \
    HOST=0.0.0.0 \
    PORT=9523 \
    DB_PATH=/app/server/data/work-hours.db \
    STATIC_DIR=/app \
    ACCESS_LOG=/app/server/data/access.log

EXPOSE 9523

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:' + (process.env.PORT || 9523) + '/api/health').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"

CMD ["node", "--disable-warning=ExperimentalWarning", "server/node-server.js"]
