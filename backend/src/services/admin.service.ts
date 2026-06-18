import prisma from "../config/database";
import { BadRequestError, ConflictError, NotFoundError } from "../utils/errors";
import { Role } from "@prisma/client";

export class AdminUserService {
  async getUsers(page = 1, limit = 20, search?: string) {
    const skip = (page - 1) * limit;
    const where: any = {};
    if (search) {
      where.OR = [
        { email: { contains: search, mode: "insensitive" } },
        { profile: { fullName: { contains: search, mode: "insensitive" } } },
      ];
    }

    const [users, total] = await Promise.all([
      prisma.user.findMany({
        where,
        include: { profile: true },
        skip,
        take: limit,
        orderBy: { createdAt: "desc" },
      }),
      prisma.user.count({ where }),
    ]);

    return {
      users: users.map((u) => ({
        id: u.id,
        email: u.email,
        role: u.role,
        isActive: u.isActive,
        createdAt: u.createdAt,
        profile: u.profile,
      })),
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    };
  }

  async updateUserRole(userId: string, role: Role) {
    const user = await prisma.user.findUnique({ where: { id: userId } });
    if (!user) throw new NotFoundError("Người dùng không tồn tại");

    return prisma.user.update({
      where: { id: userId },
      data: { role },
      include: { profile: true },
    });
  }

  async toggleUserStatus(userId: string, isActive: boolean) {
    const user = await prisma.user.findUnique({ where: { id: userId } });
    if (!user) throw new NotFoundError("Người dùng không tồn tại");

    if (user.role === "ADMIN" && !isActive) {
      throw new BadRequestError("Không thể khoá tài khoản Admin");
    }

    return prisma.user.update({
      where: { id: userId },
      data: { isActive },
      include: { profile: true },
    });
  }
}

export class AdminCategoryService {
  async create(name: string, description?: string) {
    const exists = await prisma.category.findUnique({ where: { name } });
    if (exists) throw new ConflictError("Danh mục đã tồn tại");
    return prisma.category.create({ data: { name, description } });
  }

  async getAll() {
    return prisma.category.findMany({
      include: { _count: { select: { products: true } } },
      orderBy: { name: "asc" },
    });
  }

  async update(id: string, data: { name?: string; description?: string }) {
    const cat = await prisma.category.findUnique({ where: { id } });
    if (!cat) throw new NotFoundError("Danh mục không tồn tại");
    if (data.name && data.name !== cat.name) {
      const dup = await prisma.category.findUnique({ where: { name: data.name } });
      if (dup) throw new ConflictError("Tên danh mục đã tồn tại");
    }
    return prisma.category.update({ where: { id }, data });
  }

  async delete(id: string) {
    const cat = await prisma.category.findUnique({ where: { id } });
    if (!cat) throw new NotFoundError("Danh mục không tồn tại");

    // Không cho xoá danh mục mặc định
    const DEFAULT_CATEGORY_NAME = "Chưa phân loại";
    if (cat.name === DEFAULT_CATEGORY_NAME) {
      throw new BadRequestError("Không thể xoá danh mục mặc định");
    }

    // Chuyển sản phẩm sang danh mục mặc định trước khi xoá
    let defaultCat = await prisma.category.findUnique({ where: { name: DEFAULT_CATEGORY_NAME } });
    if (!defaultCat) {
      defaultCat = await prisma.category.create({
        data: { name: DEFAULT_CATEGORY_NAME, description: "Danh mục mặc định cho sản phẩm chưa phân loại" },
      });
    }

    await prisma.product.updateMany({
      where: { categoryId: id },
      data: { categoryId: defaultCat.id },
    });

    await prisma.category.delete({ where: { id } });
    return { deleted: true };
  }
}

export class AdminProductService {
  async getAll() {
    return prisma.product.findMany({
      include: {
        category: true,
        variants: {
          include: { stockBatches: { orderBy: { createdAt: "asc" } } },
        },
      },
      orderBy: { createdAt: "desc" },
    });
  }

  async create(data: {
    categoryId: string;
    name: string;
    description?: string;
    basePrice: number;
    imageUrl?: string;
    stockQuantity?: number;
    expiryDate?: string | null;
    variants?: { size?: string; color?: string; priceModifier: number; stockQuantity: number; expiryDate?: string | null }[];
  }) {
    const cat = await prisma.category.findUnique({ where: { id: data.categoryId } });
    if (!cat) throw new NotFoundError("Danh mục không tồn tại");

    const variantsToCreate = data.variants && data.variants.length > 0
      ? data.variants
      : [{ priceModifier: 0, stockQuantity: data.stockQuantity ?? 0 }];

    const expiry = data.expiryDate ? new Date(data.expiryDate) : null;

    return prisma.product.create({
      data: {
        categoryId: data.categoryId,
        name: data.name,
        description: data.description,
        basePrice: data.basePrice,
        imageUrl: data.imageUrl,
        variants: {
          create: variantsToCreate.map((v) => ({
            size: v.size,
            color: v.color,
            priceModifier: v.priceModifier ?? 0,
            stockQuantity: v.stockQuantity,
            stockBatches: v.stockQuantity > 0
              ? {
                  create: [{
                    quantity: v.stockQuantity,
                    expiryDate: (v as any).expiryDate !== undefined
                      ? ((v as any).expiryDate ? new Date((v as any).expiryDate) : null)
                      : expiry,
                  }],
                }
              : undefined,
          })),
        },
      },
      include: {
        category: true,
        variants: { include: { stockBatches: { orderBy: { createdAt: "asc" } } } },
      },
    });
  }

  async update(
    id: string,
    data: {
      categoryId?: string;
      name?: string;
      description?: string;
      basePrice?: number;
      imageUrl?: string;
      isActive?: boolean;
      stockQuantity?: number;
      expiryDate?: string | null;
      variants?: { size?: string; color?: string; priceModifier: number; stockQuantity: number; expiryDate?: string | null }[];
    }
  ) {
    const product = await prisma.product.findUnique({
      where: { id },
      include: { variants: { include: { stockBatches: true } } },
    });
    if (!product) throw new NotFoundError("Sản phẩm không tồn tại");

    const { variants, stockQuantity, expiryDate, ...productData } = data;

    if (productData.imageUrl === "") {
      productData.imageUrl = undefined;
    }

    const variantsToSave = variants && variants.length > 0
      ? variants
      : [{ priceModifier: 0, stockQuantity: stockQuantity ?? 0 }];

    const globalExpiry = expiryDate !== undefined ? (expiryDate ? new Date(expiryDate) : null) : null;

    return prisma.$transaction(async (tx) => {
      await tx.productVariant.deleteMany({ where: { productId: id } });
      return tx.product.update({
        where: { id },
        data: {
          ...productData,
          variants: {
            create: variantsToSave.map((v) => ({
              size: v.size,
              color: v.color,
              priceModifier: v.priceModifier ?? 0,
              stockQuantity: v.stockQuantity,
              stockBatches: v.stockQuantity > 0
                ? {
                    create: [{
                      quantity: v.stockQuantity,
                      expiryDate: (v as any).expiryDate !== undefined
                        ? ((v as any).expiryDate ? new Date((v as any).expiryDate) : null)
                        : globalExpiry,
                    }],
                  }
                : undefined,
            })),
          },
        },
        include: {
          category: true,
          variants: { include: { stockBatches: { orderBy: { createdAt: "asc" } } } },
        },
      });
    });
  }

  /**
   * Nhập thêm hàng (restock) cho một biến thể cụ thể.
   * Tạo lô hàng mới với số lượng và HSD riêng biệt.
   */
  async restock(productId: string, data: {
    variantId: string;
    quantity: number;
    expiryDate?: string | null;
  }) {
    const variant = await prisma.productVariant.findFirst({
      where: { id: data.variantId, productId },
    });
    if (!variant) throw new NotFoundError("Biến thể không tồn tại hoặc không thuộc sản phẩm này");
    if (data.quantity <= 0) throw new BadRequestError("Số lượng nhập thêm phải > 0");

    return prisma.$transaction(async (tx) => {
      await tx.stockBatch.create({
        data: {
          variantId: data.variantId,
          quantity: data.quantity,
          expiryDate: data.expiryDate ? new Date(data.expiryDate) : null,
        },
      });

      await tx.productVariant.update({
        where: { id: data.variantId },
        data: { stockQuantity: { increment: data.quantity } },
      });

      return tx.product.findUnique({
        where: { id: productId },
        include: {
          category: true,
          variants: { include: { stockBatches: { orderBy: { createdAt: "asc" } } } },
        },
      });
    });
  }

  async delete(id: string) {
    const product = await prisma.product.findUnique({ where: { id } });
    if (!product) throw new NotFoundError("Sản phẩm không tồn tại");

    // Check for active orders (PLACED, PREPARING, READY)
    const activeOrderItems = await prisma.shopOrderItem.count({
      where: {
        variant: { productId: id },
        order: { status: { in: ["PLACED", "PREPARING", "READY"] } },
      },
    });
    if (activeOrderItems > 0) {
      throw new BadRequestError(
        `Không thể xoá sản phẩm "${product.name}" vì đang có ${activeOrderItems} đơn hàng chưa hoàn thành. Vui lòng hoàn thành hoặc huỷ các đơn hàng trước.`
      );
    }

    await prisma.product.delete({ where: { id } });
    return { deleted: true };
  }
}

export class AdminDishService {
  async create(data: { name: string; description?: string; price: number; imageUrl?: string }) {
    return prisma.dish.create({ data });
  }

  async getAll() {
    return prisma.dish.findMany({ orderBy: { name: "asc" } });
  }

  async update(
    id: string,
    data: { name?: string; description?: string; price?: number; imageUrl?: string; isActive?: boolean }
  ) {
    const dish = await prisma.dish.findUnique({ where: { id } });
    if (!dish) throw new NotFoundError("Món ăn không tồn tại");
    return prisma.dish.update({ where: { id }, data });
  }

  async delete(id: string) {
    const dish = await prisma.dish.findUnique({ where: { id } });
    if (!dish) throw new NotFoundError("Món ăn không tồn tại");
    await prisma.dish.delete({ where: { id } });
    return { deleted: true };
  }
}

export class AdminMenuService {
  async createMenuDay(date: string, dishIds: string[]) {
    const d = new Date(date);
    const existing = await prisma.menuDay.findUnique({ where: { date: d } });
    if (existing) throw new ConflictError("Thực đơn ngày này đã tồn tại");

    // Validate dishes
    for (const dishId of dishIds) {
      const dish = await prisma.dish.findUnique({ where: { id: dishId } });
      if (!dish) throw new NotFoundError(`Món ${dishId} không tồn tại`);
    }

    return prisma.menuDay.create({
      data: {
        date: d,
        dishes: {
          create: dishIds.map((dishId) => ({ dishId })),
        },
      },
      include: { dishes: { include: { dish: true } } },
    });
  }

  async getMenuDays(startDate?: string, endDate?: string) {
    const where: any = {};
    if (startDate && endDate) {
      where.date = { gte: new Date(startDate), lte: new Date(endDate) };
    }
    return prisma.menuDay.findMany({
      where,
      include: { dishes: { include: { dish: true } } },
      orderBy: { date: "asc" },
    });
  }

  async createMenuWeek(weekData: { date: string; dishIds: string[] }[]) {
    // Validate all referenced dishes exist in one query
    const allDishIds = [...new Set(weekData.flatMap((d) => d.dishIds))];
    if (allDishIds.length > 0) {
      const found = await prisma.dish.findMany({ where: { id: { in: allDishIds } }, select: { id: true } });
      const foundSet = new Set(found.map((d) => d.id));
      for (const id of allDishIds) {
        if (!foundSet.has(id)) throw new NotFoundError(`Món ${id} không tồn tại`);
      }
    }

    return prisma.$transaction(async (tx) => {
      const results = [];
      for (const { date, dishIds } of weekData) {
        const d = new Date(date);
        const existing = await tx.menuDay.findUnique({ where: { date: d } });

        if (existing) {
          // Remove old dish links
          await tx.menuDayDish.deleteMany({ where: { menuDayId: existing.id } });
          if (dishIds.length > 0) {
            const updated = await tx.menuDay.update({
              where: { id: existing.id },
              data: { dishes: { create: dishIds.map((dishId) => ({ dishId })) } },
              include: { dishes: { include: { dish: true } } },
            });
            results.push(updated);
          } else {
            // No dishes → remove the menu day entirely
            await tx.menuDay.delete({ where: { id: existing.id } });
          }
        } else if (dishIds.length > 0) {
          const created = await tx.menuDay.create({
            data: { date: d, dishes: { create: dishIds.map((dishId) => ({ dishId })) } },
            include: { dishes: { include: { dish: true } } },
          });
          results.push(created);
        }
      }
      return results;
    });
  }

  async updateMenuDay(id: string, dishIds: string[]) {
    const md = await prisma.menuDay.findUnique({ where: { id } });
    if (!md) throw new NotFoundError("Menu day không tồn tại");

    if (dishIds.length > 0) {
      const found = await prisma.dish.findMany({ where: { id: { in: dishIds } }, select: { id: true } });
      const foundSet = new Set(found.map((d) => d.id));
      for (const did of dishIds) {
        if (!foundSet.has(did)) throw new NotFoundError(`Món ${did} không tồn tại`);
      }
    }

    return prisma.$transaction(async (tx) => {
      await tx.menuDayDish.deleteMany({ where: { menuDayId: id } });
      return tx.menuDay.update({
        where: { id },
        data: { dishes: { create: dishIds.map((dishId) => ({ dishId })) } },
        include: { dishes: { include: { dish: true } } },
      });
    });
  }

  async deleteMenuDay(id: string) {
    const md = await prisma.menuDay.findUnique({ where: { id } });
    if (!md) throw new NotFoundError("Menu day không tồn tại");
    await prisma.menuDay.delete({ where: { id } });
    return { deleted: true };
  }
}

export class AdminOrderService {
  async getOrders(page = 1, limit = 20, type?: string, status?: string, search?: string) {
    const skip = (page - 1) * limit;

    const userSelect = {
      id: true, email: true, role: true, profile: true,
    };

    const shopWhere: any = {};
    const canteenWhere: any = {};
    if (status) {
      shopWhere.status = status;
      canteenWhere.status = status;
    }
    if (search) {
      shopWhere.OR = [
        { id: { contains: search, mode: "insensitive" } },
        { qrCode: { contains: search, mode: "insensitive" } },
        { user: { email: { contains: search, mode: "insensitive" } } },
        { user: { profile: { fullName: { contains: search, mode: "insensitive" } } } },
      ];
      canteenWhere.OR = [
        { id: { contains: search, mode: "insensitive" } },
        { qrCode: { contains: search, mode: "insensitive" } },
        { user: { email: { contains: search, mode: "insensitive" } } },
        { user: { profile: { fullName: { contains: search, mode: "insensitive" } } } },
      ];
    }

    let shopOrders: any[] = [];
    let canteenOrders: any[] = [];
    let shopTotal = 0;
    let canteenTotal = 0;

    if (!type || type === "shop") {
      [shopOrders, shopTotal] = await Promise.all([
        prisma.shopOrder.findMany({
          where: shopWhere,
          include: { items: { include: { variant: { include: { product: true } } } }, user: { select: userSelect } },
          orderBy: { createdAt: "desc" },
          skip: type === "shop" ? skip : 0,
          take: type === "shop" ? limit : 1000,
        }),
        prisma.shopOrder.count({ where: shopWhere }),
      ]);
    }

    if (!type || type === "canteen") {
      [canteenOrders, canteenTotal] = await Promise.all([
        prisma.canteenOrder.findMany({
          where: canteenWhere,
          include: { items: { include: { dish: true } }, pickupSlot: true, user: { select: userSelect } },
          orderBy: { createdAt: "desc" },
          skip: type === "canteen" ? skip : 0,
          take: type === "canteen" ? limit : 1000,
        }),
        prisma.canteenOrder.count({ where: canteenWhere }),
      ]);
    }

    const merged = [
      ...shopOrders.map((o: any) => ({ ...o, type: "shop" as const })),
      ...canteenOrders.map((o: any) => ({ ...o, type: "canteen" as const })),
    ].sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime());

    const total = shopTotal + canteenTotal;
    const paged = type ? merged : merged.slice(skip, skip + limit);

    return {
      orders: paged,
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    };
  }

  async getOrderById(type: string, id: string) {
    const userSelect = {
      id: true, email: true, role: true, profile: true,
    };

    if (type === "shop") {
      const order = await prisma.shopOrder.findUnique({
        where: { id },
        include: { items: { include: { variant: { include: { product: true } } } }, user: { select: userSelect } },
      });
      if (!order) throw new NotFoundError("Đơn hàng không tồn tại");
      return { ...order, type: "shop" };
    } else {
      const order = await prisma.canteenOrder.findUnique({
        where: { id },
        include: { items: { include: { dish: true } }, pickupSlot: true, user: { select: userSelect } },
      });
      if (!order) throw new NotFoundError("Đơn hàng không tồn tại");
      return { ...order, type: "canteen" };
    }
  }
}

export class AdminBannerService {
  async create(data: { title: string; imageUrl: string; link?: string; isActive: boolean }) {
    return prisma.banner.create({ data });
  }

  async getAll() {
    return prisma.banner.findMany({ orderBy: { createdAt: "desc" } });
  }

  async update(
    id: string,
    data: { title?: string; imageUrl?: string; link?: string; isActive?: boolean }
  ) {
    const banner = await prisma.banner.findUnique({ where: { id } });
    if (!banner) throw new NotFoundError("Banner không tồn tại");
    return prisma.banner.update({ where: { id }, data });
  }

  async delete(id: string) {
    const banner = await prisma.banner.findUnique({ where: { id } });
    if (!banner) throw new NotFoundError("Banner không tồn tại");
    await prisma.banner.delete({ where: { id } });
    return { deleted: true };
  }
}

export class AdminConfigService {
  async getAll() {
    return prisma.systemConfig.findMany();
  }

  async update(key: string, value: string) {
    return prisma.systemConfig.upsert({
      where: { key },
      update: { value },
      create: { key, value },
    });
  }
}

export class AdminReviewService {
  async getReviews(page = 1, limit = 20, productId?: string) {
    const where: any = {};
    if (productId) where.productId = productId;

    const skip = (page - 1) * limit;
    const [reviews, total] = await Promise.all([
      prisma.review.findMany({
        where,
        include: {
          user: { include: { profile: true } },
          product: true,
          order: { select: { id: true, createdAt: true } },
        },
        orderBy: { createdAt: "desc" },
        skip,
        take: limit,
      }),
      prisma.review.count({ where }),
    ]);

    return {
      reviews: reviews.map((r) => ({
        id: r.id,
        rating: r.rating,
        comment: r.comment,
        createdAt: r.createdAt,
        user: {
          id: r.user.id,
          email: r.user.email,
          fullName: r.user.profile?.fullName || "Ẩn danh",
        },
        product: { id: r.product.id, name: r.product.name, imageUrl: r.product.imageUrl },
        orderId: r.order.id,
      })),
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    };
  }

  async deleteReview(id: string) {
    await prisma.review.delete({ where: { id } });
    return { deleted: true };
  }
}

export class AdminReportService {
  async getRevenue(startDate?: string, endDate?: string, type = "all") {
    const dateFilter: any = {};
    if (startDate) dateFilter.gte = new Date(startDate);
    if (endDate) {
      const end = new Date(endDate);
      end.setHours(23, 59, 59, 999);
      dateFilter.lte = end;
    }

    const hasDateFilter = Object.keys(dateFilter).length > 0;

    let shopRevenue = 0;
    let canteenRevenue = 0;
    let shopOrders: any[] = [];
    let canteenOrders: any[] = [];

    if (type === "all" || type === "shop") {
      const shopWhere: any = {
        status: { not: "CANCELLED" },
      };
      if (hasDateFilter) shopWhere.createdAt = dateFilter;

      shopOrders = await prisma.shopOrder.findMany({
        where: shopWhere,
        select: { totalAmount: true, createdAt: true },
      });
      shopRevenue = shopOrders.reduce((sum, o) => sum + o.totalAmount, 0);
    }

    if (type === "all" || type === "canteen") {
      const canteenWhere: any = {
        status: { not: "CANCELLED" },
      };
      if (hasDateFilter) canteenWhere.createdAt = dateFilter;

      canteenOrders = await prisma.canteenOrder.findMany({
        where: canteenWhere,
        select: { totalAmount: true, createdAt: true },
      });
      canteenRevenue = canteenOrders.reduce((sum, o) => sum + o.totalAmount, 0);
    }

    // Group by date
    const revenueByDate: Record<string, { shop: number; canteen: number; total: number }> = {};

    for (const o of shopOrders) {
      const dateKey = o.createdAt.toISOString().split("T")[0];
      if (!revenueByDate[dateKey]) revenueByDate[dateKey] = { shop: 0, canteen: 0, total: 0 };
      revenueByDate[dateKey].shop += o.totalAmount;
      revenueByDate[dateKey].total += o.totalAmount;
    }

    for (const o of canteenOrders) {
      const dateKey = o.createdAt.toISOString().split("T")[0];
      if (!revenueByDate[dateKey]) revenueByDate[dateKey] = { shop: 0, canteen: 0, total: 0 };
      revenueByDate[dateKey].canteen += o.totalAmount;
      revenueByDate[dateKey].total += o.totalAmount;
    }

    return {
      summary: {
        shopRevenue,
        canteenRevenue,
        totalRevenue: shopRevenue + canteenRevenue,
        shopOrderCount: shopOrders.length,
        canteenOrderCount: canteenOrders.length,
      },
      byDate: Object.entries(revenueByDate)
        .sort(([a], [b]) => a.localeCompare(b))
        .map(([date, data]) => ({ date, ...data })),
    };
  }
}
