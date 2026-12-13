# Cliniqo server (Express API + admin site + student web app) for Render.
# Small official Node image. The app needs Node 18 or newer (package.json "engines").
FROM node:22-alpine

# Production mode makes the server require JWT_SECRET and DATABASE_URL.
ENV NODE_ENV=production

WORKDIR /app

# Copy only the package files first so Docker can cache "npm ci"
# and reinstall only when the dependencies change.
COPY package.json package-lock.json ./

# Install runtime dependencies only. The local PGlite database is a dev
# dependency and is not needed here, because production uses Supabase (DATABASE_URL).
RUN npm ci --omit=dev

# Copy the server and the two websites it serves.
COPY server ./server
COPY mobile ./mobile
COPY admin ./admin

# Run as the unprivileged "node" user that comes with the image, not as root.
USER node

# Render sets PORT itself; the server reads it (default 3000). This line is documentation.
EXPOSE 3000

CMD ["node", "server/index.js"]
