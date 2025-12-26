FROM node:18-alpine

# Set working directory
WORKDIR /app

# Copy package files first for better caching
COPY package.json package-lock.json ./

# Install dependencies
RUN npm install

# Copy full project
COPY . .

# Default command runs deployment via entrypoint
CMD ["sh", "./docker/entrypoint.sh"]
