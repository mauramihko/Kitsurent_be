import multer from 'multer';
import { Request } from 'express';
import cloudinary from '../config/cloudinary';

// 1. Simpan file sementara di memory (RAM) & batasi ukuran maks 5MB
const storage = multer.memoryStorage();

export const upload = multer({
  storage,
  limits: { fileSize: 5 * 1024 * 1024 }, // Maksimal 5MB per foto
  fileFilter: (req: Request, file: Express.Multer.File, cb) => {
    // Pastikan yang di-upload cuma file gambar
    if (file.mimetype.startsWith('image/')) {
      cb(null, true);
    } else {
      cb(new Error('Format file harus berupa gambar (JPG/PNG/WEBP)!'));
    }
  },
});

// 2. Fungsi helper untuk mengirim buffer gambar ke Cloudinary
export const uploadToCloudinary = (fileBuffer: Buffer, folder: string): Promise<string> => {
  return new Promise((resolve, reject) => {
    const uploadStream = cloudinary.uploader.upload_stream(
      { folder: `kitsurent/${folder}` },
      (error, result) => {
        if (error) return reject(error);
        if (result) return resolve(result.secure_url);
      }
    );
    uploadStream.end(fileBuffer);
  });
};