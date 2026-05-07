FROM oven/bun:1.3.13-slim AS base 
# image ที่ใช้เป็น base สำหรับทุก stage
WORKDIR /app

# Install dependencies
FROM base AS deps
# ติดตั้ง dependencies ใน stage แยกอีกทีเพื่อใช้ cache ได้ดีขึ้น
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile 
#เอาproduction ออก

# Build
FROM base AS builder
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN bun run build

# Production ****
FROM node:24-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production

# สร้าง user ไม่ให้ run as root (security)
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

COPY --from=builder /app/public ./public
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs

EXPOSE 3000
ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

CMD ["node", "server.js"]
#ไม่ใช้ standalone รัน node server.js ไม่ได้