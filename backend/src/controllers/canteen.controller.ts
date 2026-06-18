import { Request, Response, NextFunction } from "express";
import { CanteenService, OrderService } from "../services/canteen.service";

const canteenService = new CanteenService();
const orderService = new OrderService();

export class CanteenController {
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
      const data = await canteenService.getMenu(
        startDate as string,
        endDate as string
      );
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getSlots(_req: Request, res: Response, next: NextFunction) {
    try {
      const data = await canteenService.getSlots();
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async createOrder(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const { pickupSlotId, date, items } = req.body;
      const data = await canteenService.createOrder(userId, pickupSlotId, date, items);
      res.status(201).json({
        success: true,
        message: "Đặt hàng thành công",
        data,
      });
    } catch (err) {
      next(err);
    }
  }
}

export class OrderController {
  async getMyOrders(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const data = await orderService.getMyOrders(userId);
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async cancelOrder(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const data = await orderService.cancelOrder(userId, req.params.id);
      res.json({ success: true, message: "Hủy đơn thành công", data });
    } catch (err) {
      next(err);
    }
  }

  async getOrderById(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const data = await orderService.getOrderById(userId, req.params.id);
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }
}
