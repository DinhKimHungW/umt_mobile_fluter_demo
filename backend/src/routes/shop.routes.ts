import { Router } from "express";
import { ShopController, CartController } from "../controllers/shop.controller";
import { authenticate } from "../middlewares/authenticate";
import { validate } from "../middlewares/validate";
import { addToCartSchema, updateCartItemSchema, shopCheckoutSchema } from "../validators/shop.validator";

const router = Router();
const shopCtrl = new ShopController();
const cartCtrl = new CartController();

// Public — Shop browsing
router.get("/shop/banners", shopCtrl.getActiveBanners);
router.get("/shop/categories", shopCtrl.getCategories);
router.get("/shop/products", shopCtrl.getProducts);
router.get("/shop/products/:id", shopCtrl.getProductById);

// Protected — Cart
router.post("/cart", authenticate, validate(addToCartSchema), cartCtrl.addToCart);
router.get("/cart", authenticate, cartCtrl.getCart);
router.patch("/cart/items/:itemId", authenticate, validate(updateCartItemSchema), cartCtrl.updateCartItem);
router.delete("/cart/items/:itemId", authenticate, cartCtrl.removeCartItem);

// Protected — Checkout
router.post("/shop/checkout", authenticate, validate(shopCheckoutSchema), cartCtrl.checkout);

export default router;
