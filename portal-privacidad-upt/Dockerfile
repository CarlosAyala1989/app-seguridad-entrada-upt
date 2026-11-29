FROM node:24-alpine
ENV NODE_ENV=production
ENV PORT=3000
# Dominios públicos de esta variante; Dokploy puede sobrescribirlos en Environment.
ENV SITIO_PUBLICO_URL=https://ingresoupt-estudiante.fottuto.men
ENV API_BASE_URL=https://api-sin-google.fottuto.men/api
WORKDIR /app
COPY --chown=node:node package.json ./
COPY --chown=node:node src ./src
COPY --chown=node:node public ./public
USER node
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 CMD node -e "fetch('http://127.0.0.1:' + (process.env.PORT || 3000) + '/salud').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"
CMD ["node", "src/server.js"]
