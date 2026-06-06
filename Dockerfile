# Stage 1: Base image with Node.js runtime
FROM node:20-alpine AS base

# Set working directory inside the container
WORKDIR /app

# Copy package files first (Docker layer caching optimization)
COPY package.json package-lock.json* ./

# Install production dependencies only
RUN npm ci --omit=dev 2>/dev/null || npm install --omit=dev

# Copy application source code
COPY server.js ./

# Create non-root user for security (production best practice)
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001 -G nodejs && \
    chown -R nodejs:nodejs /app

USER nodejs

# Expose the port the app listens on
EXPOSE 3000

# Health check using Node.js (no extra packages needed on Alpine)
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/health',(r)=>{process.exit(r.statusCode===200?0:1)}).on('error',()=>process.exit(1))"

# Start the application
CMD ["node", "server.js"]
