import { Request, Response } from 'express';
import pool from '../config/db';
import { uploadToCloudinary } from '../middleware/uploadMiddleware';

// 1. Mengambil semua data kostum
export const getAllCostumes = async (req: Request, res: Response) => {
    try {
        const result = await pool.query('SELECT * FROM costumes ORDER BY id DESC');
        res.status(200).json({
            success: true,
            message: 'Berhasil mengambil data kostum',
            data: result.rows,
        });
    } catch (error) {
        console.error('Error saat mengambil kostum:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server' });
    }
};

// 2. Mengambil detail kostum berdasarkan ID
export const getCostumeById = async (req: Request, res: Response) => {
    const { id } = req.params;
    try {
        const result = await pool.query('SELECT * FROM costumes WHERE id = $1', [id]);
        if (result.rows.length === 0) {
            return res.status(404).json({ success: false, message: 'Kostum tidak ditemukan' });
        }
        res.status(200).json({
            success: true,
            message: 'Berhasil mengambil detail kostum',
            data: result.rows[0],
        });
    } catch (error) {
        console.error('Error saat mengambil detail kostum:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server' });
    }
};

// 3. Menambahkan kostum baru (Mendukung Bulk Insert dari Thunder Client & Single Upload)
export const createCostume = async (req: Request, res: Response) => {
    try {
        // Mendukung kiriman array costumes atau objek tunggal
        const costumesData = req.body.costumes || [req.body];
        const insertedCostumes = [];

        for (const item of costumesData) {
            const { name, category, desc, price, image } = item;

            if (!name) {
                return res.status(400).json({ success: false, message: 'Nama kostum tidak boleh kosong!' });
            }

            let imageUrl = image || null;
            
            // Jika ada file gambar yang dikirim lewat form-data / multer
            if (req.file) {
                imageUrl = await uploadToCloudinary(req.file.buffer, 'costumes');
            }

            const query = `
                INSERT INTO costumes (name, category, description, price_per_day, image_url) 
                VALUES ($1, $2, $3, $4, $5) 
                RETURNING *;
            `;
            
            const values = [name, category, desc, price, imageUrl];
            const newCostume = await pool.query(query, values);
            insertedCostumes.push(newCostume.rows[0]);
        }

        res.status(201).json({
            success: true,
            message: 'Data kostum berhasil ditambahkan!',
            data: insertedCostumes,
        });
    } catch (error) {
        console.error('Error saat menambah kostum:', error);
        res.status(500).json({ success: false, message: 'Gagal menambahkan kostum' });
    }
};

// 4. Memperbarui data kostum
export const updateCostume = async (req: Request, res: Response) => {
    const { id } = req.params;
    const { name, category, price_per_day, stock, old_image_url } = req.body;

    try {
        let imageUrl = old_image_url;
        
        if (req.file) {
            imageUrl = await uploadToCloudinary(req.file.buffer, 'costumes');
        }

        const query = `
            UPDATE costumes 
            SET name = $1, category = $2, price_per_day = $3, stock = $4, image_url = $5 
            WHERE id = $6 
            RETURNING *;
        `;
        const values = [name, category, price_per_day, stock || 1, imageUrl, id];
        const updated = await pool.query(query, values);

        if (updated.rows.length === 0) {
            return res.status(404).json({ success: false, message: 'Kostum tidak ditemukan' });
        }

        res.status(200).json({
            success: true,
            message: 'Data kostum berhasil diperbarui',
            data: updated.rows[0],
        });
    } catch (error) {
        console.error('Error saat update kostum:', error);
        res.status(500).json({ success: false, message: 'Gagal memperbarui kostum' });
    }
};

// 5. Menghapus kostum (Admin)
export const deleteCostume = async (req: Request, res: Response) => {
    const { id } = req.params;
    try {
        const deleted = await pool.query('DELETE FROM costumes WHERE id = $1 RETURNING *', [id]);
        if (deleted.rows.length === 0) {
            return res.status(404).json({ success: false, message: 'Kostum tidak ditemukan' });
        }
        res.status(200).json({
            success: true,
            message: 'Kostum berhasil dihapus',
        });
    } catch (error) {
        console.error('Error saat menghapus kostum:', error);
        res.status(500).json({ success: false, message: 'Gagal menghapus kostum' });
    }
};