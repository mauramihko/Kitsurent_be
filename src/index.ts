import express from 'express';
import cors from 'cors'; 
import dotenv from 'dotenv';
import userRoutes from './routes/userRoutes';
import costumeRoutes from './routes/costumeRoutes';
import rentalRoutes from './routes/rentalRoutes';

dotenv.config();
const app = express();

// 1. Middleware wajib di atas sebelum route
app.use(cors()); 
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// 2. Daftarkan rute API di sini (JANGAN di bawah export/listen!)
app.use('/api/users', userRoutes);
app.use('/api/costumes', costumeRoutes);
app.use('/api/rentals', rentalRoutes);

// 3. Endpoint utama (Home)
app.get('/', (req, res) => {
  res.json({ message: 'API KitsuRent berjalan dengan sukses!' });
});

// 4. Konfigurasi Port untuk lokal (aman untuk Vercel)
if (process.env.NODE_ENV !== 'production') {
  const PORT = process.env.PORT || 5000;
  app.listen(PORT, () => {
    console.log(`Server KitsuRent berjalan di port ${PORT}`);
  });
}

export default app;