import { Router } from "express";
import {
  AdminUserController,
  AdminCategoryController,
  AdminProductController,
  AdminDishController,
  AdminMenuController,
  AdminOrderController,
  AdminBannerController,
  AdminConfigController,
  AdminReviewController,
  AdminReportController,
} from "../controllers/admin.controller";
import { authenticate } from "../middlewares/authenticate";
import { authorize } from "../middlewares/authorize";
import { validate } from "../middlewares/validate";
import {
  createCategorySchema,
  updateCategorySchema,
  createProductSchema,
  updateProductSchema,
  restockSchema,
  createDishSchema,
  updateDishSchema,
  createMenuDaySchema,
  createMenuWeekSchema,
  updateMenuDaySchema,
  updateUserRoleSchema,
  updateUserStatusSchema,
  createBannerSchema,
  updateBannerSchema,
  updateConfigSchema,
} from "../validators/admin.validator";

const router = Router();

// All admin routes require ADMIN role
router.use(authenticate, authorize("ADMIN"));

// ─── Users ──────────────────────────────────────────────
const userCtrl = new AdminUserController();
router.get("/admin/users", userCtrl.getUsers);
router.patch("/admin/users/:id/role", validate(updateUserRoleSchema), userCtrl.updateRole);
router.patch("/admin/users/:id/status", validate(updateUserStatusSchema), userCtrl.toggleStatus);

// ─── Categories ─────────────────────────────────────────
const catCtrl = new AdminCategoryController();
router.post("/admin/categories", validate(createCategorySchema), catCtrl.create);
router.get("/admin/categories", catCtrl.getAll);
router.put("/admin/categories/:id", validate(updateCategorySchema), catCtrl.update);
router.delete("/admin/categories/:id", catCtrl.delete);

// ─── Products ───────────────────────────────────────────
const prodCtrl = new AdminProductController();
router.get("/admin/products", prodCtrl.getAll);
router.post("/admin/products", validate(createProductSchema), prodCtrl.create);
router.put("/admin/products/:id", validate(updateProductSchema), prodCtrl.update);
router.delete("/admin/products/:id", prodCtrl.delete);
router.post("/admin/products/:id/restock", validate(restockSchema), prodCtrl.restock);

// ─── Dishes ─────────────────────────────────────────────
const dishCtrl = new AdminDishController();
router.post("/admin/dishes", validate(createDishSchema), dishCtrl.create);
router.get("/admin/dishes", dishCtrl.getAll);
router.put("/admin/dishes/:id", validate(updateDishSchema), dishCtrl.update);
router.delete("/admin/dishes/:id", dishCtrl.delete);

// ─── Menu ───────────────────────────────────────────────
const menuCtrl = new AdminMenuController();
router.post("/admin/menu/week", validate(createMenuWeekSchema), menuCtrl.createWeek);
router.post("/admin/menu", validate(createMenuDaySchema), menuCtrl.create);
router.get("/admin/menu", menuCtrl.getAll);
router.put("/admin/menu/:id", validate(updateMenuDaySchema), menuCtrl.update);
router.delete("/admin/menu/:id", menuCtrl.delete);

// ─── Orders ─────────────────────────────────────────────
const orderCtrl = new AdminOrderController();
router.get("/admin/orders", orderCtrl.getOrders);
router.get("/admin/orders/:type/:id", orderCtrl.getOrderById);

// ─── Banners ────────────────────────────────────────────
const bannerCtrl = new AdminBannerController();
router.post("/admin/banners", validate(createBannerSchema), bannerCtrl.create);
router.get("/admin/banners", bannerCtrl.getAll);
router.put("/admin/banners/:id", validate(updateBannerSchema), bannerCtrl.update);
router.delete("/admin/banners/:id", bannerCtrl.delete);

// ─── Config ─────────────────────────────────────────────
const configCtrl = new AdminConfigController();
router.get("/admin/config", configCtrl.getAll);
router.patch("/admin/config/:key", validate(updateConfigSchema), configCtrl.update);

// ─── Reports ────────────────────────────────────────────
const reportCtrl = new AdminReportController();
router.get("/admin/reports/revenue", reportCtrl.getRevenue);

// ─── Reviews ────────────────────────────────────────────
const reviewCtrl = new AdminReviewController();
router.get("/admin/reviews", reviewCtrl.getReviews);
router.delete("/admin/reviews/:id", reviewCtrl.deleteReview);

export default router;
