# Install dependencies
FROM oven/bun:latest AS dependencies
WORKDIR /app

RUN --mount=type=bind,source=./package.json,target=/app/package.json \
	bun install --production

# Build the application
FROM oven/bun:latest AS build
WORKDIR /app

COPY --from=dependencies /app/node_modules ./node_modules
COPY . .

RUN bunx --bun vite build --mode production

# Development stage
FROM oven/bun:latest AS development
WORKDIR /app
VOLUME /app

RUN --mount=type=bind,source=./package.json,target=/app/package.json \
	bun install

EXPOSE 5173
CMD ["bunx", "--bun", "vite", "--host"]

# Production stage
FROM nginx:stable-alpine-slim AS production

COPY --from=build /app/dist/ /usr/share/nginx/html
COPY nginx.conf /etc/nginx/nginx.conf

EXPOSE 5173
CMD ["nginx", "-g", "daemon off;"]