import prisma from "../config/database";
import { BadRequestError, NotFoundError } from "../utils/errors";
import { CanteenOrderStatus, ShopOrderStatus } from "@prisma/client";

// BR-06: Valid state transitions
const VALID_TRANSITIONS: Record<string, string[]> = {
  PLACED: ["PREPARING"],
  PREPARING: ["READY"],
  READY: ["COMPLETED"],
};

export class StaffService {
  /**
   * Get orders by date (both shop + canteen) for staff
   */
  async getOrders(date?: string, slotId?: string) {
    const canteenWhere: any = {};
    const shopWhere: any = {};

    if (date) {
      const d = new Date(date);
      const start = new Date(d);
      start.setHours(0, 0, 0, 0);
      const end = new Date(d);
      end.setHours(23, 59, 59, 999);
      canteenWhere.date = { gte: start, lte: end };
      shopWhere.createdAt = { gte: start, lte: end };
    }

    if (slotId) {
      canteenWhere.pickupSlotId = slotId;
    }

    const userSelect = {
      id: true,
      email: true,
      role: true,
      isActive: true,
      createdAt: true,
      updatedAt: true,
      profile: true,
    };

    const [canteenOrders, shopOrders] = await Promise.all([
      prisma.canteenOrder.findMany({
        where: canteenWhere,
        include: {
          items: { include: { dish: true } },
          pickupSlot: true,
          user: { select: userSelect },
        },
        orderBy: { createdAt: "asc" },
      }),
      prisma.shopOrder.findMany({
        where: shopWhere,
        include: {
          items: { include: { variant: { include: { product: true } } } },
          user: { select: userSelect },
        },
        orderBy: { createdAt: "asc" },
      }),
    ]);

    // Merge into unified format
    const merged = [
      ...canteenOrders.map((o) => ({
        id: o.id,
        canteenOrderId: o.id,
        shopOrderId: null as string | null,
        type: "canteen" as const,
        status: o.status,
        totalAmount: o.totalAmount,
        paymentMethod: null as string | null,
        qrCode: o.qrCode,
        createdAt: o.createdAt,
        items: o.items,
        user: o.user,
        pickupSlot: o.pickupSlot,
      })),
      ...shopOrders.map((o) => ({
        id: o.id,
        canteenOrderId: null as string | null,
        shopOrderId: o.id,
        type: "shop" as const,
        status: o.status,
        totalAmount: o.totalAmount,
        paymentMethod: o.paymentMethod,
        qrCode: o.qrCode,
        createdAt: o.createdAt,
        items: o.items,
        user: o.user,
        pickupSlot: null,
      })),
    ];

    merged.sort(
      (a, b) => new Date(a.createdAt).getTime() - new Date(b.createdAt).getTime()
    );

    return merged;
  }

  /**
   * Update order status — BR-06 State Machine (both shop + canteen)
   */
  async updateOrderStatus(
    type: string,
    orderId: string,
    newStatus: string
  ) {
    if (type === "canteen") {
      const order = await prisma.canteenOrder.findUnique({
        where: { id: orderId },
      });
      if (!order) throw new NotFoundError("Đơn hàng không tồn tại");

      const allowed = VALID_TRANSITIONS[order.status];
      if (!allowed || !allowed.includes(newStatus)) {
        throw new BadRequestError(
          `Không thể chuyển trạng thái từ ${order.status} sang ${newStatus}. ` +
            `Luồng hợp lệ: PLACED → PREPARING → READY → COMPLETED`
        );
      }

      return prisma.canteenOrder.update({
        where: { id: orderId },
        data: { status: newStatus as CanteenOrderStatus },
        include: {
          items: { include: { dish: true } },
          pickupSlot: true,
        },
      });
    } else {
      const order = await prisma.shopOrder.findUnique({
        where: { id: orderId },
      });
      if (!order) throw new NotFoundError("Đơn hàng không tồn tại");

      const allowed = VALID_TRANSITIONS[order.status];
      if (!allowed || !allowed.includes(newStatus)) {
        throw new BadRequestError(
          `Không thể chuyển trạng thái từ ${order.status} sang ${newStatus}. ` +
            `Luồng hợp lệ: PLACED → PREPARING → READY → COMPLETED`
        );
      }

      return prisma.shopOrder.update({
        where: { id: orderId },
        data: { status: newStatus as ShopOrderStatus },
        include: {
          items: { include: { variant: { include: { product: true } } } },
        },
      });
    }
  }

  /**
   * Scan QR — BR-05: one-time QR (both shop + canteen)
   */
  async scanQr(qrCode: string) {
    const userSelect = {
      id: true,
      email: true,
      role: true,
      isActive: true,
      createdAt: true,
      updatedAt: true,
      profile: true,
    };

    // Try canteen order first
    const canteenOrder = await prisma.canteenOrder.findUnique({
      where: { qrCode },
      include: {
        items: { include: { dish: true } },
        pickupSlot: true,
        user: { select: userSelect },
      },
    });

    if (canteenOrder) {
      if (canteenOrder.status === "COMPLETED") {
        throw new BadRequestError("Mã QR đã được sử dụng trước đó");
      }
      if (canteenOrder.status === "CANCELLED") {
        throw new BadRequestError("Đơn hàng đã bị hủy");
      }
      return prisma.canteenOrder.update({
        where: { id: canteenOrder.id },
        data: { status: "COMPLETED" },
        include: {
          items: { include: { dish: true } },
          pickupSlot: true,
          user: { select: userSelect },
        },
      });
    }

    // Try shop order
    const shopOrder = await prisma.shopOrder.findUnique({
      where: { qrCode },
      include: {
        items: { include: { variant: { include: { product: true } } } },
        user: { select: userSelect },
      },
    });

    if (shopOrder) {
      if (shopOrder.status === "COMPLETED") {
        throw new BadRequestError("Mã QR đã được sử dụng trước đó");
      }
      if (shopOrder.status === "CANCELLED") {
        throw new BadRequestError("Đơn hàng đã bị hủy");
      }
      return prisma.shopOrder.update({
        where: { id: shopOrder.id },
        data: { status: "COMPLETED" },
        include: {
          items: { include: { variant: { include: { product: true } } } },
          user: { select: userSelect },
        },
      });
    }

    throw new BadRequestError("Mã QR không hợp lệ hoặc đã hết hạn");
  }

  /**
   * Get weekly menu — dùng cho staff xem thực đơn được đồng bộ từ admin
   */
  async getMenu(startDate: string, endDate: string) {
    const start = new Date(startDate);
    const end = new Date(endDate);
    end.setHours(23, 59, 59, 999);

    return prisma.menuDay.findMany({
      where: { date: { gte: start, lte: end } },
      include: {
        dishes: {
          include: { dish: true },
          orderBy: { dish: { name: "asc" } },
        },
      },
      orderBy: { date: "asc" },
    });
  }

  /**
   * Toggle sold-out cho MenuDayDish — cập nhật realtime
   */
  async toggleSoldOut(menuDayDishId: string, isSoldOut: boolean) {
    const mdd = await prisma.menuDayDish.findUnique({
      where: { id: menuDayDishId },
    });
    if (!mdd) throw new NotFoundError("Menu day dish không tồn tại");

    return prisma.menuDayDish.update({
      where: { id: menuDayDishId },
      data: { isSoldOut },
      include: { dish: true, menuDay: true },
    });
  }
}
