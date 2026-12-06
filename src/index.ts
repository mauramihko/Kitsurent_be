import express from 'express';
import cors from 'cors'; 
import dotenv from 'dotenv';
import userRoutes from './routes/userRoutes';
import costumeRoutes from './routes/costumeRoutes';
import rentalRoutes from './routes/rentalRoutes';

dotenv.config();
const app = express();

// 2. Wajib dipasang sebelum route
app.use(cors()); 

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Daftarkan endpoint utama
app.use('/api/users', userRoutes);
app.use('/api/costumes', costumeRoutes);
app.use('/api/rentals', rentalRoutes);

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
    console.log(`Server KitsuRent berjalan di port ${PORT}`);
});