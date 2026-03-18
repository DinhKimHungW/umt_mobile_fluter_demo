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
    await prisma.category.delete({ where: { id } });
    return { deleted: true };
  }
}

export class AdminProductService {
  async create(data: {
    categoryId: string;
    name: string;
    description?: string;
    basePrice: number;
    imageUrl?: string;
    stockQuantity?: number;
    expiryDate?: string | null;
    variants?: { size?: string; color?: string; priceModifier: number; stockQuantity: number }[];
  }) {
    const cat = await prisma.category.findUnique({ where: { id: data.categoryId } });
    if (!cat) throw new NotFoundError("Danh mục không tồn tại");

    // If no variants provided, auto-create a default variant
    const variantsToCreate = data.variants && data.variants.length > 0
      ? data.variants
      : [{ priceModifier: 0, stockQuantity: data.stockQuantity ?? 0 }];

    return prisma.product.create({
      data: {
        categoryId: data.categoryId,
        name: data.name,
        description: data.description,
        basePrice: data.basePrice,
        imageUrl: data.imageUrl,
        expiryDate: data.expiryDate ? new Date(data.expiryDate) : null,
        variants: { create: variantsToCreate },
      },
      include: { category: true, variants: true },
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
      variants?: { size?: string; color?: string; priceModifier: number; stockQuantity: number }[];
    }
  ) {
    const product = await prisma.product.findUnique({ where: { id } });
    if (!product) throw new NotFoundError("Sản phẩm không tồn tại");

    const { variants, stockQuantity, expiryDate, ...productData } = data;

    // Clean empty imageUrl
    if (productData.imageUrl === "") {
      productData.imageUrl = undefined;
    }

    // Determine variants to save
    const variantsToSave = variants && variants.length > 0
      ? variants
      : [{ priceModifier: 0, stockQuantity: stockQuantity ?? 0 }];

    return prisma.$transaction(async (tx) => {
      await tx.productVariant.deleteMany({ where: { productId: id } });
      return tx.product.update({
        where: { id },
        data: {
          ...productData,
          expiryDate: expiryDate !== undefined ? (expiryDate ? new Date(expiryDate) : null) : undefined,
          variants: { create: variantsToSave },
        },
        include: { category: true, variants: true },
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

  async deleteMenuDay(id: string) {
    const md = await prisma.menuDay.findUnique({ where: { id } });
    if (!md) throw new NotFoundError("Menu day không tồn tại");
    await prisma.menuDay.delete({ where: { id } });
    return { deleted: true };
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

export class AdminReportService {
  async getRevenue(startDate?: string, endDate?: string, type = "all") {
    const dateFilter: any = {};
    if (startDate) dateFilter.gte = new Date(startDate);
    if (endDate) dateFilter.lte = new Date(endDate);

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
