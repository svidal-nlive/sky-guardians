# Build stage: compile the React/TypeScript app
FROM node:20-alpine AS builder

WORKDIR /app

# Copy the monorepo root for dependency resolution
COPY . .

# Install dependencies
RUN npm install

# Build the web app
WORKDIR /app/apps/web
RUN npm run build

# Runtime stage: serve with nginx
FROM nginx:alpine

# Copy built app from builder
COPY --from=builder /app/apps/web/dist /usr/share/nginx/html

# Copy nginx config for SPA routing (all routes → index.html)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Expose port 80 (Traefik will handle HTTPS)
EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
