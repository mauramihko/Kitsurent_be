import { Router } from 'express';
import { createRental, getAllRentals, updateRentalStatus } from '../controllers/rentalController';
import { upload } from '../middleware/uploadMiddleware';
import { verifyToken } from '../middleware/authMiddleware';

const router = Router();

// Mengajukan sewa dengan 2 file sekaligus: id_card_image dan payment_proof
router.post(
    '/', 
    verifyToken, 
    upload.fields([
        { name: 'id_card_image', maxCount: 1 },
        { name: 'payment_proof', maxCount: 1 }
    ]), 
    createRental
);

router.get('/', verifyToken, getAllRentals);
router.put('/:id/status', verifyToken, updateRentalStatus);

export default router;