const express = require('express');
const ProductController = require('../controllers/product.controller');
const authJWT = require('../middlewares/authJWT');

const router = express.Router();

router.get('/', ProductController.getAll);
router.get('/:id', ProductController.getById);

router.post('/', authJWT, ProductController.create);
router.put('/:id', authJWT, ProductController.update);
router.patch('/:id', authJWT, ProductController.update);
router.delete('/:id', authJWT, ProductController.remove);

module.exports = router;