import { Request, Response, NextFunction } from "express";
import {
  AdminUserService,
  AdminCategoryService,
  AdminProductService,
  AdminDishService,
  AdminMenuService,
  AdminBannerService,
  AdminConfigService,
  AdminReportService,
} from "../services/admin.service";

const userSvc = new AdminUserService();
const catSvc = new AdminCategoryService();
const prodSvc = new AdminProductService();
const dishSvc = new AdminDishService();
const menuSvc = new AdminMenuService();
const bannerSvc = new AdminBannerService();
const configSvc = new AdminConfigService();
const reportSvc = new AdminReportService();

// ─── Users ──────────────────────────────────────────────
export class AdminUserController {
  async getUsers(req: Request, res: Response, next: NextFunction) {
    try {
      const { page, limit, search } = req.query;
      const data = await userSvc.getUsers(
        page ? parseInt(page as string) : 1,
        limit ? parseInt(limit as string) : 20,
        search as string
      );
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async updateRole(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await userSvc.updateUserRole(req.params.id, req.body.role);
      res.json({ success: true, message: "Cập nhật thành công", data });
    } catch (err) {
      next(err);
    }
  }

  async toggleStatus(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await userSvc.toggleUserStatus(req.params.id, req.body.isActive);
      res.json({ success: true, message: "Cập nhật thành công", data });
    } catch (err) {
      next(err);
    }
  }
}

// ─── Categories ─────────────────────────────────────────
export class AdminCategoryController {
  async create(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await catSvc.create(req.body.name, req.body.description);
      res.status(201).json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getAll(_req: Request, res: Response, next: NextFunction) {
    try {
      const data = await catSvc.getAll();
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async update(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await catSvc.update(req.params.id, req.body);
      res.json({ success: true, message: "Cập nhật thành công", data });
    } catch (err) {
      next(err);
    }
  }

  async delete(req: Request, res: Response, next: NextFunction) {
    try {
      await catSvc.delete(req.params.id);
      res.json({ success: true, message: "Xóa thành công" });
    } catch (err) {
      next(err);
    }
  }
}

// ─── Products ───────────────────────────────────────────
export class AdminProductController {
  async create(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await prodSvc.create(req.body);
      res.status(201).json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async update(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await prodSvc.update(req.params.id, req.body);
      res.json({ success: true, message: "Cập nhật thành công", data });
    } catch (err) {
      next(err);
    }
  }

  async delete(req: Request, res: Response, next: NextFunction) {
    try {
      await prodSvc.delete(req.params.id);
      res.json({ success: true, message: "Xóa thành công" });
    } catch (err) {
      next(err);
    }
  }
}

// ─── Dishes ─────────────────────────────────────────────
export class AdminDishController {
  async create(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await dishSvc.create(req.body);
      res.status(201).json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getAll(_req: Request, res: Response, next: NextFunction) {
    try {
      const data = await dishSvc.getAll();
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async update(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await dishSvc.update(req.params.id, req.body);
      res.json({ success: true, message: "Cập nhật thành công", data });
    } catch (err) {
      next(err);
    }
  }

  async delete(req: Request, res: Response, next: NextFunction) {
    try {
      await dishSvc.delete(req.params.id);
      res.json({ success: true, message: "Xóa thành công" });
    } catch (err) {
      next(err);
    }
  }
}

// ─── Menu ───────────────────────────────────────────────
export class AdminMenuController {
  async create(req: Request, res: Response, next: NextFunction) {
    try {
      const { date, dishIds } = req.body;
      const data = await menuSvc.createMenuDay(date, dishIds);
      res.status(201).json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getAll(req: Request, res: Response, next: NextFunction) {
    try {
      const { startDate, endDate } = req.query;
      const data = await menuSvc.getMenuDays(
        startDate as string,
        endDate as string
      );
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async delete(req: Request, res: Response, next: NextFunction) {
    try {
      await menuSvc.deleteMenuDay(req.params.id);
      res.json({ success: true, message: "Xóa thành công" });
    } catch (err) {
      next(err);
    }
  }
}

// ─── Banners ────────────────────────────────────────────
export class AdminBannerController {
  async create(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await bannerSvc.create(req.body);
      res.status(201).json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getAll(_req: Request, res: Response, next: NextFunction) {
    try {
      const data = await bannerSvc.getAll();
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async update(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await bannerSvc.update(req.params.id, req.body);
      res.json({ success: true, message: "Cập nhật thành công", data });
    } catch (err) {
      next(err);
    }
  }

  async delete(req: Request, res: Response, next: NextFunction) {
    try {
      await bannerSvc.delete(req.params.id);
      res.json({ success: true, message: "Xóa thành công" });
    } catch (err) {
      next(err);
    }
  }
}

// ─── Config ─────────────────────────────────────────────
export class AdminConfigController {
  async getAll(_req: Request, res: Response, next: NextFunction) {
    try {
      const data = await configSvc.getAll();
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async update(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await configSvc.update(req.params.key, req.body.value);
      res.json({ success: true, message: "Cập nhật thành công", data });
    } catch (err) {
      next(err);
    }
  }
}

// ─── Reports ────────────────────────────────────────────
export class AdminReportController {
  async getRevenue(req: Request, res: Response, next: NextFunction) {
    try {
      const { startDate, endDate, type } = req.query;
      const data = await reportSvc.getRevenue(
        startDate as string,
        endDate as string,
        (type as string) || "all"
      );
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }
}
