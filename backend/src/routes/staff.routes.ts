import { Router } from "express";
import { StaffController } from "../controllers/staff.controller";
import { authenticate } from "../middlewares/authenticate";
import { authorize } from "../middlewares/authorize";
import { validate } from "../middlewares/validate";
import {
  updateOrderStatusSchema,
  scanQrSchema,
  toggleSoldOutSchema,
} from "../validators/staff.validator";

const router = Router();
const ctrl = new StaffController();

// All staff routes require CANTEEN_STAFF or ADMIN role
router.use(authenticate, authorize("CANTEEN_STAFF", "ADMIN"));

router.get("/staff/menu", ctrl.getMenu);
router.get("/staff/orders", ctrl.getOrders);
router.patch(
  "/staff/orders/:type/:id/status",
  validate(updateOrderStatusSchema),
  ctrl.updateOrderStatus
);
router.post("/staff/orders/scan-qr", validate(scanQrSchema), ctrl.scanQr);
router.patch(
  "/staff/menu/:menuDayDishId/sold-out",
  validate(toggleSoldOutSchema),
  ctrl.toggleSoldOut
);

export default router;
