# -------------------------------
# Stage 1: Build React App
# -------------------------------
FROM node:18-alpine AS build

# Set working directory
WORKDIR /app

# Copy package files and install dependencies
COPY package.json package-lock.json ./
RUN npm ci

# Copy the rest of the app
COPY . .

# Set environment variables
ARG REACT_APP_VERSION=v1
ENV REACT_APP_VERSION=${REACT_APP_VERSION}
ENV NODE_OPTIONS="--max-old-space-size=2048"

# Build the React app
RUN npm run build

# -------------------------------
# Stage 2: Serve with Nginx
# -------------------------------
FROM nginx:stable-alpine

# Remove default Nginx static files
RUN rm -rf /usr/share/nginx/html/*

# Copy built files from the build stage
COPY --from=build /app/build /usr/share/nginx/html

# Set permissions
RUN chmod -R 755 /usr/share/nginx/html

# Expose port 80
EXPOSE 80

# Start Nginx in the foreground
CMD ["nginx", "-g", "daemon off;"]

