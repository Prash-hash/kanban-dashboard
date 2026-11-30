
# Stage 1: Build React application
FROM node:22-alpine AS build

WORKDIR /app

COPY package*.json ./

RUN npm ci

COPY . .

RUN npm run build


# Stage 2: Serve application using Nginx
FROM nginxinc/nginx-unprivileged:alpine

# Temporarily use root to update Alpine security packages
USER root
RUN apk upgrade --no-cache

# Return to the unprivileged Nginx user
USER 101

# Copy production build
COPY --from=build /app/dist /usr/share/nginx/html

# Nginx unprivileged image listens on port 8080
EXPOSE 8080

# Container health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
