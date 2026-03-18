import { Router } from "express";
import { AuthController, UserController } from "../controllers/auth.controller";
import { authenticate } from "../middlewares/authenticate";
import { validate } from "../middlewares/validate";
import { registerSchema, loginSchema, updateProfileSchema, forgotPasswordSchema, resetPasswordSchema } from "../validators/auth.validator";

const router = Router();
const authCtrl = new AuthController();
const userCtrl = new UserController();

// Public
router.post("/auth/register", validate(registerSchema), authCtrl.register);
router.post("/auth/login", validate(loginSchema), authCtrl.login);
router.post("/auth/forgot-password", validate(forgotPasswordSchema), authCtrl.forgotPassword);
router.post("/auth/reset-password", validate(resetPasswordSchema), authCtrl.resetPassword);

// Protected
router.get("/users/profile", authenticate, userCtrl.getProfile);
router.put("/users/profile", authenticate, validate(updateProfileSchema), userCtrl.updateProfile);

export default router;
