import { Request, Response } from 'express';
import pool from '../config/db';
import { uploadToCloudinary } from '../middleware/uploadMiddleware';

// 1. Mengajukan penyewaan kostum baru + Upload file KTP & Bukti Bayar
export const createRental = async (req: Request, res: Response) => {
    const { user_id, costume_id, start_date, end_date, total_price } = req.body;
    
    // Menangkap file jamak (multiple files) dari middleware upload.fields
    const files = req.files as { [fieldname: string]: Express.Multer.File[] };

    try {
        let idCardUrl = null;
        let paymentProofUrl = null;

        // Jika ada file KTP yang di-upload
        if (files && files['id_card_image'] && files['id_card_image'][0]) {
            idCardUrl = await uploadToCloudinary(files['id_card_image'][0].buffer, 'rentals/id_cards');
        }

        // Jika ada file bukti pembayaran yang di-upload
        if (files && files['payment_proof'] && files['payment_proof'][0]) {
            paymentProofUrl = await uploadToCloudinary(files['payment_proof'][0].buffer, 'rentals/payments');
        }

        const query = `
            INSERT INTO rentals (user_id, costume_id, start_date, end_date, total_price, id_card_image, payment_proof) 
            VALUES ($1, $2, $3, $4, $5, $6, $7) 
            RETURNING *;
        `;
        const values = [user_id, costume_id, start_date, end_date, total_price, idCardUrl, paymentProofUrl];
        const newRental = await pool.query(query, values);

        res.status(201).json({
            success: true,
            message: 'Pengajuan sewa kostum berhasil dibuat!',
            data: newRental.rows[0],
        });
    } catch (error) {
        console.error('Error saat membuat transaksi sewa:', error);
        res.status(500).json({ success: false, message: 'Gagal memproses penyewaan' });
    }
};

// 2. Melihat semua daftar transaksi sewa (Join dengan tabel User & Costume)
export const getAllRentals = async (req: Request, res: Response) => {
    try {
        const query = `
            SELECT 
                rentals.*, 
                users.name AS renter_name, 
                costumes.name AS costume_name 
            FROM rentals
            JOIN users ON rentals.user_id = users.id
            JOIN costumes ON rentals.costume_id = costumes.id
            ORDER BY rentals.created_at DESC;
        `;
        const result = await pool.query(query);
        
        res.status(200).json({
            success: true,
            message: 'Berhasil mengambil data penyewaan',
            data: result.rows,
        });
    } catch (error) {
        console.error('Error saat mengambil data sewa:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server' });
    }
};

// 3. Mengubah status sewa (Misal: 'Pending Verification' -> 'Active' / 'Completed')
export const updateRentalStatus = async (req: Request, res: Response) => {
    const { id } = req.params;
    const { status } = req.body; 

    try {
        const query = `
            UPDATE rentals 
            SET status = $1 
            WHERE id = $2 
            RETURNING *;
        `;
        const updatedRental = await pool.query(query, [status, id]);

        if (updatedRental.rows.length === 0) {
            return res.status(404).json({ success: false, message: 'Data penyewaan tidak ditemukan' });
        }

        res.status(200).json({
            success: true,
            message: `Status sewa berhasil diubah menjadi ${status}`,
            data: updatedRental.rows[0],
        });
    } catch (error) {
        console.error('Error saat update status sewa:', error);
        res.status(500).json({ success: false, message: 'Gagal memperbarui status sewa' });
    }
};