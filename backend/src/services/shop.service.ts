import prisma from "../config/database";
import { BadRequestError, NotFoundError } from "../utils/errors";
import { v4 as uuidv4 } from "uuid";
import { PaymentMethod } from "@prisma/client";

export class ShopService {
  // ─── Banners (active only) ────────────────────────────
  async getActiveBanners() {
    return prisma.banner.findMany({
      where: { isActive: true },
      orderBy: { createdAt: "desc" },
    });
  }

  // ─── Categories ───────────────────────────────────────
  async getCategories() {
    return prisma.category.findMany({ orderBy: { name: "asc" } });
  }

  // ─── Products (pagination, filter, search) ───────────
  async getProducts(query: {
    page?: number;
    limit?: number;
    categoryId?: string;
    search?: string;
    sortBy?: string;
  }) {
    const page = Math.max(query.page || 1, 1);
    const limit = Math.min(Math.max(query.limit || 10, 1), 50);
    const skip = (page - 1) * limit;

    const where: any = { isActive: true };
    if (query.categoryId) where.categoryId = query.categoryId;
    if (query.search) {
      where.name = { contains: query.search, mode: "insensitive" };
    }

    let orderBy: any = { createdAt: "desc" };
    if (query.sortBy === "price_asc") orderBy = { basePrice: "asc" };
    if (query.sortBy === "price_desc") orderBy = { basePrice: "desc" };
    if (query.sortBy === "name") orderBy = { name: "asc" };

    const [products, total] = await Promise.all([
      prisma.product.findMany({
        where,
        include: { category: true, variants: true },
        orderBy,
        skip,
        take: limit,
      }),
      prisma.product.count({ where }),
    ]);

    return {
      products,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async getProductById(id: string) {
    const product = await prisma.product.findUnique({
      where: { id },
      include: { category: true, variants: true },
    });
    if (!product) throw new NotFoundError("Sản phẩm không tồn tại");
    return product;
  }
}

export class CartService {
  /**
   * Add to Cart — BR-07: kiểm tra stock
   */
  async addToCart(userId: string, variantId: string, quantity: number) {
    // Kiểm tra variant tồn tại và có stock
    const variant = await prisma.productVariant.findUnique({
      where: { id: variantId },
      include: { product: true },
    });
    if (!variant) throw new NotFoundError("Biến thể sản phẩm không tồn tại");
    if (!variant.product.isActive) {
      throw new BadRequestError("Sản phẩm đã ngừng kinh doanh");
    }
    if (variant.product.expiryDate && new Date(variant.product.expiryDate) < new Date()) {
      throw new BadRequestError(`Sản phẩm "${variant.product.name}" đã hết hạn sử dụng và không thể đặt mua`);
    }

    // BR-07: Sold-out check
    if (variant.stockQuantity <= 0) {
      throw new BadRequestError("Sản phẩm/biến thể đã hết hàng. Vui lòng chọn mục khác");
    }
    if (variant.stockQuantity < quantity) {
      throw new BadRequestError(
        `Chỉ còn ${variant.stockQuantity} sản phẩm trong kho`
      );
    }

    // Tìm hoặc tạo cart
    let cart = await prisma.cart.findUnique({ where: { userId } });
    if (!cart) {
      cart = await prisma.cart.create({ data: { userId } });
    }

    // Upsert cart item
    const existingItem = await prisma.cartItem.findUnique({
      where: { cartId_variantId: { cartId: cart.id, variantId } },
    });

    if (existingItem) {
      const newQty = existingItem.quantity + quantity;
      if (newQty > variant.stockQuantity) {
        throw new BadRequestError(
          `Chỉ còn ${variant.stockQuantity} sản phẩm trong kho`
        );
      }
      return prisma.cartItem.update({
        where: { id: existingItem.id },
        data: { quantity: newQty },
        include: { variant: { include: { product: true } } },
      });
    }

    return prisma.cartItem.create({
      data: { cartId: cart.id, variantId, quantity },
      include: { variant: { include: { product: true } } },
    });
  }

  async getCart(userId: string) {
    let cart = await prisma.cart.findUnique({
      where: { userId },
      include: {
        items: {
          include: {
            variant: { include: { product: true } },
          },
        },
      },
    });
    if (!cart) {
      cart = await prisma.cart.create({
        data: { userId },
        include: {
          items: {
            include: {
              variant: { include: { product: true } },
            },
          },
        },
      });
    }

    // Tính tổng
    const totalAmount = cart.items.reduce((sum, item) => {
      const price = item.variant.product.basePrice + item.variant.priceModifier;
      return sum + price * item.quantity;
    }, 0);

    return { ...cart, totalAmount };
  }

  async updateCartItem(userId: string, itemId: string, quantity: number) {
    const cart = await prisma.cart.findUnique({ where: { userId } });
    if (!cart) throw new NotFoundError("Giỏ hàng không tồn tại");

    const item = await prisma.cartItem.findFirst({
      where: { id: itemId, cartId: cart.id },
      include: { variant: true },
    });
    if (!item) throw new NotFoundError("Sản phẩm trong giỏ không tồn tại");

    // quantity = 0 → remove
    if (quantity === 0) {
      await prisma.cartItem.delete({ where: { id: itemId } });
      return { deleted: true };
    }

    if (quantity > item.variant.stockQuantity) {
      throw new BadRequestError(
        `Chỉ còn ${item.variant.stockQuantity} sản phẩm trong kho`
      );
    }

    return prisma.cartItem.update({
      where: { id: itemId },
      data: { quantity },
      include: { variant: { include: { product: true } } },
    });
  }

  async removeCartItem(userId: string, itemId: string) {
    const cart = await prisma.cart.findUnique({ where: { userId } });
    if (!cart) throw new NotFoundError("Giỏ hàng không tồn tại");

    const item = await prisma.cartItem.findFirst({
      where: { id: itemId, cartId: cart.id },
    });
    if (!item) throw new NotFoundError("Sản phẩm trong giỏ không tồn tại");

    await prisma.cartItem.delete({ where: { id: itemId } });
    return { deleted: true };
  }

  /**
   * Checkout Shop — BR-07 re-check stock, decrease stock, generate QR
   */
  async checkout(userId: string, paymentMethod: PaymentMethod) {
    const cart = await prisma.cart.findUnique({
      where: { userId },
      include: {
        items: {
          include: {
            variant: { include: { product: true } },
          },
        },
      },
    });
    if (!cart || cart.items.length === 0) {
      throw new BadRequestError("Giỏ hàng trống");
    }

    // BR-07: Re-validate stock for every item
    for (const item of cart.items) {
      if (!item.variant.product.isActive) {
        throw new BadRequestError(
          `Sản phẩm "${item.variant.product.name}" đã ngừng kinh doanh`
        );
      }
      if (item.variant.product.expiryDate && new Date(item.variant.product.expiryDate) < new Date()) {
        throw new BadRequestError(
          `Sản phẩm "${item.variant.product.name}" đã hết hạn sử dụng và không thể đặt mua`
        );
      }
      if (item.variant.stockQuantity < item.quantity) {
        throw new BadRequestError(
          `Sản phẩm "${item.variant.product.name}" (${item.variant.size || ""}${item.variant.color ? " " + item.variant.color : ""}) chỉ còn ${item.variant.stockQuantity} trong kho`
        );
      }
    }

    // Transaction: create order + decrease stock + clear cart
    const result = await prisma.$transaction(async (tx) => {
      let totalAmount = 0;
      const orderItems: { variantId: string; quantity: number; price: number }[] = [];

      for (const item of cart.items) {
        const unitPrice = item.variant.product.basePrice + item.variant.priceModifier;
        const lineTotal = unitPrice * item.quantity;
        totalAmount += lineTotal;
        orderItems.push({
          variantId: item.variantId,
          quantity: item.quantity,
          price: unitPrice,
        });

        // Decrease stock
        await tx.productVariant.update({
          where: { id: item.variantId },
          data: { stockQuantity: { decrement: item.quantity } },
        });
      }

      const qrCode = `SHOP-${uuidv4()}`;

      const order = await tx.shopOrder.create({
        data: {
          userId,
          totalAmount,
          paymentMethod,
          qrCode,
          items: {
            create: orderItems,
          },
        },
        include: { items: { include: { variant: { include: { product: true } } } } },
      });

      // Clear cart
      await tx.cartItem.deleteMany({ where: { cartId: cart.id } });

      return order;
    });

    return result;
  }
}
