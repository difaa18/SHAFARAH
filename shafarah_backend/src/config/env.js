import 'dotenv/config';
export const env = {
  nodeEnv: process.env.NODE_ENV ?? 'development',
  port: Number(process.env.PORT ?? 3000),
  clientOrigin: process.env.CLIENT_ORIGIN ?? '*',
  db: { host: process.env.DB_HOST ?? '127.0.0.1', port: Number(process.env.DB_PORT ?? 3306), user: process.env.DB_USER ?? 'root', password: process.env.DB_PASSWORD ?? '', database: process.env.DB_NAME ?? 'shafarah' },
  accessSecret: process.env.JWT_ACCESS_SECRET,
  refreshSecret: process.env.JWT_REFRESH_SECRET,
  accessTtl: process.env.ACCESS_TOKEN_TTL ?? '15m',
  refreshDays: Number(process.env.REFRESH_TOKEN_DAYS ?? 30),
  resetMinutes: Number(process.env.PASSWORD_RESET_TTL_MINUTES ?? 15),
};
if (!env.accessSecret || !env.refreshSecret) throw new Error('JWT_ACCESS_SECRET dan JWT_REFRESH_SECRET wajib diatur.');
