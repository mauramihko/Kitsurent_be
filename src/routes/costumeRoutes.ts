import { Router } from 'express';
import { getAllCostumes, getCostumeById, createCostume, updateCostume, deleteCostume } from '../controllers/costumeController';
import { upload } from '../middleware/uploadMiddleware';
import { verifyToken } from '../middleware/authMiddleware';

const router = Router();

router.get('/', getAllCostumes);
router.get('/:id', getCostumeById);

// Menambah & update kostum diproteksi token & middleware upload 1 foto
router.post('/', verifyToken, upload.single('image'), createCostume);
router.put('/:id', verifyToken, upload.single('image'), updateCostume);
router.delete('/:id', verifyToken, deleteCostume);

export default router;