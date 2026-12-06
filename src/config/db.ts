import 'dotenv/config';
import { Pool } from 'pg';

// Membuat pool koneksi ke database PostgreSQL di Aiven
const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD,
  database: process.env.DB_DATABASE || 'defaultdb',
  port: Number(process.env.DB_PORT) || 5432,
  ssl: {
    rejectUnauthorized: false, 
  },
});

// Cek koneksi saat file ini dipanggil
pool.on('connect', () => {
  console.log('Terhubung ke database PostgreSQL Aiven!');
});

export default pool;