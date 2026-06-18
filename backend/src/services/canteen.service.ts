import prisma from "../config/database";
import { BadRequestError, NotFoundError } from "../utils/errors";
import { v4 as uuidv4 } from "uuid";

const DEFAULT_PICKUP_SLOTS = [
  { startTime: "10:30", endTime: "11:00", maxCapacity: 20 },
  { startTime: "11:00", endTime: "11:30", maxCapacity: 30 },
  { startTime: "11:30", endTime: "12:00", maxCapacity: 30 },
  { startTime: "12:00", endTime: "12:30", maxCapacity: 30 },
  { startTime: "12:30", endTime: "13:00", maxCapacity: 20 },
  { startTime: "13:00", endTime: "13:30", maxCapacity: 15 },
];

async function ensureDefaultPickupSlots() {
  const count = await prisma.pickupSlot.count();
  if (count > 0) return;
  await prisma.pickupSlot.createMany({ data: DEFAULT_PICKUP_SLOTS });
}

export class CanteenService {
  /**
   * Get menu by date range
   */
  async getMenu(startDate: string, endDate: string) {
    const start = new Date(startDate);
    const end = new Date(endDate);
    end.setHours(23, 59, 59, 999);

    return prisma.menuDay.findMany({
      where: {
        date: { gte: start, lte: end },
      },
      include: {
        dishes: {
          include: { dish: true },
        },
      },
      orderBy: { date: "asc" },
    });
  }

  /**
   * Get available pickup slots
   */
  async getSlots() {
    await ensureDefaultPickupSlots();
    return prisma.pickupSlot.findMany({
      orderBy: { startTime: "asc" },
    });
  }

  /**
   * Create Canteen Order — BR-03, BR-04, BR-07
   */
  async createOrder(
    userId: string,
    pickupSlotId: string,
    dateStr: string,
    items: { dishId: string; quantity: number }[]
  ) {
    const orderDate = new Date(dateStr);

    // ── BR-03: Cut-off time check ──────────────────────
    await this.validateCutoffTime(orderDate);

    // ── BR-04: Slot capacity check ─────────────────────
    await this.validateSlotCapacity(pickupSlotId, orderDate);

    // ── BR-07: Sold-out check ──────────────────────────
    await this.validateDishesAvailability(dateStr, items);

    // Build order in transaction
    const result = await prisma.$transaction(async (tx) => {
      let totalAmount = 0;
      const orderItems: { dishId: string; quantity: number; price: number }[] = [];

      for (const item of items) {
        const dish = await tx.dish.findUnique({ where: { id: item.dishId } });
        if (!dish) throw new NotFoundError(`Món ăn ${item.dishId} không tồn tại`);
        if (!dish.isActive) throw new BadRequestError(`Món "${dish.name}" đã ngừng phục vụ`);

        const lineTotal = dish.price * item.quantity;
        totalAmount += lineTotal;
        orderItems.push({
          dishId: item.dishId,
          quantity: item.quantity,
          price: dish.price,
        });
      }

      const qrCode = `CANTEEN-${uuidv4()}`;

      const order = await tx.canteenOrder.create({
        data: {
          userId,
          pickupSlotId,
          date: orderDate,
          totalAmount,
          qrCode,
          items: { create: orderItems },
        },
        include: {
          items: { include: { dish: true } },
          pickupSlot: true,
        },
      });

      return order;
    });

    return result;
  }

  /**
   * BR-03: Không cho đặt sau CANTEEN_CUTOFF_TIME
   */
  private async validateCutoffTime(orderDate: Date) {
    const config = await prisma.systemConfig.findUnique({
      where: { key: "CANTEEN_CUTOFF_TIME" },
    });
    const cutoffStr = config?.value || "12:00";
    const [cutoffH, cutoffM] = cutoffStr.split(":").map(Number);

    const now = new Date();
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    const targetDay = new Date(orderDate.getFullYear(), orderDate.getMonth(), orderDate.getDate());

    // Nếu đặt cho ngày hôm nay → check cutoff
    if (targetDay.getTime() === today.getTime()) {
      const cutoffToday = new Date(today);
      cutoffToday.setHours(cutoffH, cutoffM, 0, 0);

      if (now >= cutoffToday) {
        throw new BadRequestError(
          `Đã quá thời điểm chốt đơn (${cutoffStr}). Không thể đặt món cho ngày hôm nay`
        );
      }
    }

    // Nếu đặt cho ngày trong quá khứ
    if (targetDay < today) {
      throw new BadRequestError("Không thể đặt món cho ngày trong quá khứ");
    }
  }

  /**
   * BR-04: Slot capacity
   */
  private async validateSlotCapacity(pickupSlotId: string, orderDate: Date) {
    await ensureDefaultPickupSlots();
    const slot = await prisma.pickupSlot.findUnique({
      where: { id: pickupSlotId },
    });
    if (!slot) throw new NotFoundError("Khung giờ nhận món không tồn tại");

    const startOfDay = new Date(orderDate);
    startOfDay.setHours(0, 0, 0, 0);
    const endOfDay = new Date(orderDate);
    endOfDay.setHours(23, 59, 59, 999);

    const orderCount = await prisma.canteenOrder.count({
      where: {
        pickupSlotId,
        date: { gte: startOfDay, lte: endOfDay },
        status: { notIn: ["CANCELLED"] },
      },
    });

    if (orderCount >= slot.maxCapacity) {
      throw new BadRequestError(
        `Khung giờ ${slot.startTime}-${slot.endTime} đã đủ suất. Vui lòng chọn khung giờ khác`
      );
    }
  }

  /**
   * BR-07: Dish sold-out check against MenuDayDish
   */
  private async validateDishesAvailability(
    dateStr: string,
    items: { dishId: string; quantity: number }[]
  ) {
    const menuDay = await prisma.menuDay.findUnique({
      where: { date: new Date(dateStr) },
      include: { dishes: true },
    });

    if (!menuDay) {
      throw new BadRequestError("Chưa có thực đơn cho ngày này");
    }

    for (const item of items) {
      const menuDayDish = menuDay.dishes.find((d) => d.dishId === item.dishId);
      if (!menuDayDish) {
        throw new BadRequestError(`Món ăn không có trong thực đơn ngày ${dateStr}`);
      }
      if (menuDayDish.isSoldOut) {
        const dish = await prisma.dish.findUnique({ where: { id: item.dishId } });
        throw new BadRequestError(
          `Món "${dish?.name || item.dishId}" đã hết. Vui lòng chọn mục khác`
        );
      }
    }
  }
}

export class OrderService {
  /**
   * Lấy tất cả đơn hàng (shop + canteen) của user
   */
  async getMyOrders(userId: string) {
    const [shopOrders, canteenOrders] = await Promise.all([
      prisma.shopOrder.findMany({
        where: { userId },
        include: { items: { include: { variant: { include: { product: true } } } } },
        orderBy: { createdAt: "desc" },
      }),
      prisma.canteenOrder.findMany({
        where: { userId },
        include: { items: { include: { dish: true } }, pickupSlot: true },
        orderBy: { createdAt: "desc" },
      }),
    ]);

    return { shopOrders, canteenOrders };
  }

  /**
   * Cancel order — BR-06: chỉ PLACED mới được hủy; BR-03: trước cut-off
   */
  async cancelOrder(userId: string, orderId: string) {
    // Thử tìm canteen order
    const canteenOrder = await prisma.canteenOrder.findFirst({
      where: { id: orderId, userId },
    });

    if (canteenOrder) {
      return this.cancelCanteenOrder(canteenOrder);
    }

    // Thử tìm shop order
    const shopOrder = await prisma.shopOrder.findFirst({
      where: { id: orderId, userId },
      include: { items: true },
    });

    if (shopOrder) {
      return this.cancelShopOrder(shopOrder);
    }

    throw new NotFoundError("Đơn hàng không tồn tại");
  }

  /**
   * BR-06: Cancel chỉ khi PLACED
   * BR-03: trước cutoff cho canteen
   */
  private async cancelCanteenOrder(order: any) {
    if (order.status !== "PLACED") {
      throw new BadRequestError(
        "Chỉ có thể hủy đơn khi đơn đang ở trạng thái 'Đã đặt' (PLACED)"
      );
    }

    // BR-03: cutoff check cho hủy đơn
    const config = await prisma.systemConfig.findUnique({
      where: { key: "CANTEEN_CUTOFF_TIME" },
    });
    const cutoffStr = config?.value || "12:00";
    const [cutoffH, cutoffM] = cutoffStr.split(":").map(Number);

    const now = new Date();
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    const orderDay = new Date(order.date);
    const targetDay = new Date(orderDay.getFullYear(), orderDay.getMonth(), orderDay.getDate());

    if (targetDay.getTime() === today.getTime()) {
      const cutoff = new Date(today);
      cutoff.setHours(cutoffH, cutoffM, 0, 0);
      if (now >= cutoff) {
        throw new BadRequestError(
          `Đã quá thời điểm chốt đơn (${cutoffStr}). Không thể hủy đơn cho ngày hôm nay`
        );
      }
    }

    return prisma.canteenOrder.update({
      where: { id: order.id },
      data: { status: "CANCELLED" },
      include: { items: { include: { dish: true } }, pickupSlot: true },
    });
  }

  /**
   * BR-06: Cancel chỉ khi PLACED, hoàn lại stock
   */
  private async cancelShopOrder(order: any) {
    if (order.status !== "PLACED") {
      throw new BadRequestError(
        "Chỉ có thể hủy đơn khi đơn đang ở trạng thái 'Đã đặt' (PLACED)"
      );
    }

    return prisma.$transaction(async (tx) => {
      // Hoàn lại stock
      for (const item of order.items) {
        await tx.stockBatch.create({
          data: {
            variantId: item.variantId,
            quantity: item.quantity,
            expiryDate: null,
          },
        });
        await tx.productVariant.update({
          where: { id: item.variantId },
          data: { stockQuantity: { increment: item.quantity } },
        });
      }

      return tx.shopOrder.update({
        where: { id: order.id },
        data: { status: "CANCELLED" },
        include: { items: { include: { variant: { include: { product: true } } } } },
      });
    });
  }

  async getOrderById(userId: string, orderId: string) {
    // Try shop order
    const shopOrder = await prisma.shopOrder.findFirst({
      where: { id: orderId, userId },
      include: { items: { include: { variant: { include: { product: true } } } } },
    });
    if (shopOrder) return { ...shopOrder, type: "shop" };

    // Try canteen order
    const canteenOrder = await prisma.canteenOrder.findFirst({
      where: { id: orderId, userId },
      include: { items: { include: { dish: true } }, pickupSlot: true },
    });
    if (canteenOrder) return { ...canteenOrder, type: "canteen" };

    throw new NotFoundError("Đơn hàng không tồn tại");
  }
}
