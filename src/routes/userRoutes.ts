import { Router } from 'express';
import { getAllUsers, registerUser, loginUser } from '../controllers/userController';
import { verifyToken } from '../middleware/authMiddleware';

const router = Router();

router.post('/register', registerUser);
router.post('/login', loginUser);
router.get('/', verifyToken, getAllUsers); // Wajib pakai token untuk melihat daftar user

export default router;