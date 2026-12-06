import { Request, Response } from 'express';
import pool from '../config/db';
import jwt from 'jsonwebtoken';

// Fungsi helper buat bikin token JWT (berlaku 7 hari)
const generateToken = (user: any) => {
    return jwt.sign(
        { id: user.id, email: user.email, role: user.role },
        process.env.JWT_SECRET || 'secret',
        { expiresIn: '7d' }
    );
};

// 1. Mengambil semua data pengguna (Admin)
export const getAllUsers = async (req: Request, res: Response) => {
    try {
        const result = await pool.query('SELECT id, name, email, role, created_at FROM users ORDER BY id DESC');
        res.status(200).json({
            success: true,
            message: 'Berhasil mengambil data pengguna',
            data: result.rows,
        });
    } catch (error) {
        console.error('Error saat mengambil data user:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server' });
    }
};

// 2. Mendaftarkan user baru (Register) + Langsung Generate Token
export const registerUser = async (req: Request, res: Response) => {
    const { name, email, password } = req.body;

    try {
        const userExists = await pool.query('SELECT * FROM users WHERE email = $1', [email]);
        if (userExists.rows.length > 0) {
            return res.status(400).json({
                success: false,
                message: 'Email sudah terdaftar, silakan gunakan email lain.',
            });
        }

        const query = `
            INSERT INTO users (name, email, password, role) 
            VALUES ($1, $2, $3, 'renter') 
            RETURNING id, name, email, role, created_at;
        `;
        const values = [name, email, password];
        const newUser = await pool.query(query, values);
        const user = newUser.rows[0];

        // Buat token supaya user langsung otomatis login setelah register
        const token = generateToken(user);

        res.status(201).json({
            success: true,
            message: 'Registrasi berhasil!',
            token: token,
            data: user,
        });
    } catch (error) {
        console.error('Error saat registrasi user:', error);
        res.status(500).json({ success: false, message: 'Gagal melakukan registrasi' });
    }
};

// 3. Login user + Generate Token
export const loginUser = async (req: Request, res: Response) => {
    const { email, password } = req.body;

    try {
        const result = await pool.query('SELECT * FROM users WHERE email = $1 AND password = $2', [email, password]);
        if (result.rows.length === 0) {
            return res.status(401).json({
                success: false,
                message: 'Email atau password salah',
            });
        }

        const user = result.rows[0];
        const token = generateToken(user);

        res.status(200).json({
            success: true,
            message: 'Login berhasil',
            token: token,
            data: {
                id: user.id,
                name: user.name,
                email: user.email,
                role: user.role,
            },
        });
    } catch (error) {
        console.error('Error saat login:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server' });
    }
};