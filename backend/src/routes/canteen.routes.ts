import { Router } from "express";
import { CanteenController, OrderController } from "../controllers/canteen.controller";
import { authenticate } from "../middlewares/authenticate";
import { validate } from "../middlewares/validate";
import { createCanteenOrderSchema } from "../validators/canteen.validator";

const router = Router();
const canteenCtrl = new CanteenController();
const orderCtrl = new OrderController();

// Public — Menu browsing
router.get("/canteen/menu", canteenCtrl.getMenu);
router.get("/canteen/slots", canteenCtrl.getSlots);

// Protected — Canteen orders
router.post(
  "/canteen/orders",
  authenticate,
  validate(createCanteenOrderSchema),
  canteenCtrl.createOrder
);

// Protected -- My orders (both Shop & Canteen)
router.get("/orders/me", authenticate, orderCtrl.getMyOrders);

// Protected -- Order detail
router.get("/orders/:id", authenticate, orderCtrl.getOrderById);

// Protected -- Cancel
router.post("/orders/:id/cancel", authenticate, orderCtrl.cancelOrder);

export default router;
