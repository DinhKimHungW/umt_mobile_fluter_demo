import { Router } from "express";
import { ShopController, CartController, ReviewController } from "../controllers/shop.controller";
import { authenticate } from "../middlewares/authenticate";
import { validate } from "../middlewares/validate";
import { addToCartSchema, updateCartItemSchema, shopCheckoutSchema, createReviewSchema } from "../validators/shop.validator";

const router = Router();
const shopCtrl = new ShopController();
const cartCtrl = new CartController();
const reviewCtrl = new ReviewController();

// Public — Shop browsing
router.get("/shop/banners", shopCtrl.getActiveBanners);
router.get("/shop/categories", shopCtrl.getCategories);
router.get("/shop/products/featured", shopCtrl.getFeaturedProducts);
router.get("/shop/products", shopCtrl.getProducts);
router.get("/shop/products/:id", shopCtrl.getProductById);

// Public — Product reviews
router.get("/shop/products/:id/reviews", reviewCtrl.getProductReviews);

// Protected — Cart
router.post("/cart", authenticate, validate(addToCartSchema), cartCtrl.addToCart);
router.get("/cart", authenticate, cartCtrl.getCart);
router.patch("/cart/items/:itemId", authenticate, validate(updateCartItemSchema), cartCtrl.updateCartItem);
router.delete("/cart/items/:itemId", authenticate, cartCtrl.removeCartItem);

// Protected — Checkout
router.post("/shop/checkout", authenticate, validate(shopCheckoutSchema), cartCtrl.checkout);

// Protected — Reviews
router.post("/shop/reviews", authenticate, validate(createReviewSchema), reviewCtrl.createReview);
router.get("/shop/orders/:orderId/reviews", authenticate, reviewCtrl.getOrderReviews);

export default router;
