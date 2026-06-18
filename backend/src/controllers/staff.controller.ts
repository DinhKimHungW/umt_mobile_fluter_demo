import { Request, Response, NextFunction } from "express";
import { StaffService } from "../services/staff.service";

const staffService = new StaffService();

export class StaffController {
  async getMenu(req: Request, res: Response, next: NextFunction) {
    try {
      const { startDate, endDate } = req.query;
      if (!startDate || !endDate) {
        res.status(400).json({
          success: false,
          message: "Vui lòng cung cấp startDate và endDate",
        });
        return;
      }
      const data = await staffService.getMenu(
        startDate as string,
        endDate as string
      );
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getOrders(req: Request, res: Response, next: NextFunction) {
    try {
      const { date, slotId } = req.query;
      const data = await staffService.getOrders(
        date as string | undefined,
        slotId as string | undefined
      );
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async updateOrderStatus(req: Request, res: Response, next: NextFunction) {
    try {
      const { status } = req.body;
      const data = await staffService.updateOrderStatus(
        req.params.type,
        req.params.id,
        status
      );
      res.json({ success: true, message: "Cập nhật thành công", data });
    } catch (err) {
      next(err);
    }
  }

  async scanQr(req: Request, res: Response, next: NextFunction) {
    try {
      const { qrCode } = req.body;
      const data = await staffService.scanQr(qrCode);
      res.json({ success: true, message: "Xác thực QR thành công", data });
    } catch (err) {
      next(err);
    }
  }

  async toggleSoldOut(req: Request, res: Response, next: NextFunction) {
    try {
      const { isSoldOut } = req.body;
      const data = await staffService.toggleSoldOut(
        req.params.menuDayDishId,
        isSoldOut
      );
      res.json({ success: true, message: "Cập nhật thành công", data });
    } catch (err) {
      next(err);
    }
  }
}
