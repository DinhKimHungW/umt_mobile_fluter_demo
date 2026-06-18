import prisma from "../config/database";
import { BadRequestError, NotFoundError } from "../utils/errors";
import { v4 as uuidv4 } from "uuid";
import { PaymentMethod, type ProductVariant, type StockBatch } from "@prisma/client";

type StockBatchLike = Pick<StockBatch, "quantity" | "expiryDate">;
type VariantWithOptionalBatches = ProductVariant & {
  stockBatches?: StockBatchLike[];
};

function startOfToday() {
  const today = new Date();
  today.setHours(0, 0, 0, 0);
  return today;
}

function getAvailableStock(stockBatches: StockBatchLike[]) {
  const today = startOfToday();
  return stockBatches
    .filter((batch) => (
      batch.quantity > 0 &&
      (batch.expiryDate === null || batch.expiryDate >= today)
    ))
    .reduce((sum, batch) => sum + batch.quantity, 0);
}

function exposeAvailableStock<T extends { variants?: VariantWithOptionalBatches[] }>(product: T): T {
  if (!product.variants) return product;
  return {
    ...product,
    variants: product.variants.map((variant) => ({
      ...variant,
      stockQuantity: getAvailableStock(variant.stockBatches ?? []),
    })),
  };
}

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
        include: {
          category: true,
          variants: { include: { stockBatches: { orderBy: { createdAt: "asc" } } } },
        },
        orderBy,
        skip,
        take: limit,
      }),
      prisma.product.count({ where }),
    ]);

    return {
      products: products.map(exposeAvailableStock),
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
      include: {
        category: true,
        variants: { include: { stockBatches: { orderBy: { createdAt: "asc" } } } },
      },
    });
    if (!product) throw new NotFoundError("Sản phẩm không tồn tại");

    // Attach review stats
    const reviewAgg = await prisma.review.aggregate({
      where: { productId: id },
      _avg: { rating: true },
      _count: { rating: true },
    });

    return {
      ...exposeAvailableStock(product),
      averageRating: reviewAgg._avg.rating || 0,
      reviewCount: reviewAgg._count.rating,
    };
  }

  // ─── Featured products (most purchased) ──────────────
  async getFeaturedProducts(limit: number = 10) {
    // Aggregate total sold quantity per product via ShopOrderItem → variant → product
    const topVariants = await prisma.shopOrderItem.groupBy({
      by: ["variantId"],
      _sum: { quantity: true },
    });

    // Map variant → product and aggregate
    const productSales = new Map<string, number>();
    for (const tv of topVariants) {
      const variant = await prisma.productVariant.findUnique({
        where: { id: tv.variantId },
        select: { productId: true },
      });
      if (variant) {
        productSales.set(
          variant.productId,
          (productSales.get(variant.productId) || 0) + (tv._sum.quantity || 0)
        );
      }
    }

    // Sort by total sold descending
    const sorted = [...productSales.entries()].sort((a, b) => b[1] - a[1]);
    const topIds = sorted.slice(0, limit).map((e) => e[0]);

    if (topIds.length === 0) {
      // Fallback: return newest products
      const products = await prisma.product.findMany({
        where: { isActive: true },
        include: {
          category: true,
          variants: { include: { stockBatches: { orderBy: { createdAt: "asc" } } } },
        },
        orderBy: { createdAt: "desc" },
        take: limit,
      });
      return products.map((p) => ({ ...exposeAvailableStock(p), totalSold: 0 }));
    }

    const products = await prisma.product.findMany({
      where: { id: { in: topIds }, isActive: true },
      include: {
        category: true,
        variants: { include: { stockBatches: { orderBy: { createdAt: "asc" } } } },
      },
    });

    // Re-attach totalSold and sort
    return products
      .map((p) => ({ ...exposeAvailableStock(p), totalSold: productSales.get(p.id) || 0 }))
      .sort((a, b) => b.totalSold - a.totalSold);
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
      include: { product: true, stockBatches: { orderBy: { createdAt: "asc" } } },
    });
    if (!variant) throw new NotFoundError("Biến thể sản phẩm không tồn tại");
    if (!variant.product.isActive) {
      throw new BadRequestError("Sản phẩm đã ngừng kinh doanh");
    }

    // Tính stock khả dụng (chỉ các lô chưa hết hạn)
    const availableStock = getAvailableStock(variant.stockBatches);

    if (availableStock <= 0) {
      throw new BadRequestError("Sản phẩm/biến thể đã hết hàng hoặc hết hạn sử dụng. Vui lòng chọn mục khác");
    }
    if (availableStock < quantity) {
      throw new BadRequestError(
        `Chỉ còn ${availableStock} sản phẩm còn hạn trong kho`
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
      if (newQty > availableStock) {
        throw new BadRequestError(
          `Chỉ còn ${availableStock} sản phẩm còn hạn trong kho`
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
      include: {
        variant: {
          include: {
            product: true,
            stockBatches: { orderBy: { createdAt: "asc" } },
          },
        },
      },
    });
    if (!item) throw new NotFoundError("Sản phẩm trong giỏ không tồn tại");

    // quantity = 0 → remove
    if (quantity === 0) {
      await prisma.cartItem.delete({ where: { id: itemId } });
      return { deleted: true };
    }

    if (!item.variant.product.isActive) {
      throw new BadRequestError("Sản phẩm đã ngừng kinh doanh");
    }

    const availableStock = getAvailableStock(item.variant.stockBatches);
    if (quantity > availableStock) {
      throw new BadRequestError(
        `Chỉ còn ${availableStock} sản phẩm còn hạn trong kho`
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
            variant: {
              include: {
                product: true,
                stockBatches: { orderBy: { createdAt: "asc" } },
              },
            },
          },
        },
      },
    });
    if (!cart || cart.items.length === 0) {
      throw new BadRequestError("Giỏ hàng trống");
    }

    // BR-07: Re-validate stock for every item (only non-expired batches)
    for (const item of cart.items) {
      if (!item.variant.product.isActive) {
        throw new BadRequestError(
          `Sản phẩm "${item.variant.product.name}" đã ngừng kinh doanh`
        );
      }
      const availableStock = getAvailableStock(item.variant.stockBatches);
      if (availableStock < item.quantity) {
        throw new BadRequestError(
          `Sản phẩm "${item.variant.product.name}" (${item.variant.size || ""}${item.variant.color ? " " + item.variant.color : ""}) chỉ còn ${availableStock} sản phẩm còn hạn trong kho`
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

        // Decrease stock via FIFO batch deduction
        const variantWithBatches = await tx.productVariant.findUnique({
          where: { id: item.variantId },
          include: { stockBatches: { orderBy: { createdAt: "asc" } } },
        });
        if (!variantWithBatches) {
          throw new NotFoundError("Biến thể sản phẩm không tồn tại");
        }
        let remaining = item.quantity;
        const batchNow = startOfToday();
        for (const batch of variantWithBatches.stockBatches) {
          if (remaining <= 0) break;
          if (batch.quantity <= 0) continue;
          if (batch.expiryDate !== null && batch.expiryDate < batchNow) continue; // skip expired
          const deduct = Math.min(batch.quantity, remaining);
          await tx.stockBatch.update({
            where: { id: batch.id },
            data: { quantity: { decrement: deduct } },
          });
          remaining -= deduct;
        }
        if (remaining > 0) {
          throw new BadRequestError(
            `Sản phẩm "${item.variant.product.name}" không đủ số lượng khả dụng`
          );
        }

        await tx.productVariant.update({
          where: { id: item.variantId },
          data: { stockQuantity: Math.max(0, variantWithBatches.stockQuantity - item.quantity) },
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

// ─── REVIEW SERVICE ─────────────────────────────────────

export class ReviewService {
  /**
   * Submit a review for a product in a completed order.
   * Validates: order is COMPLETED, belongs to user, product was in the order, no duplicate.
   */
  async createReview(
    userId: string,
    data: { productId: string; orderId: string; rating: number; comment?: string }
  ) {
    // 1. Order must exist, belong to user, and be COMPLETED
    const order = await prisma.shopOrder.findUnique({
      where: { id: data.orderId },
      include: { items: { include: { variant: true } } },
    });
    if (!order) throw new NotFoundError("Đơn hàng không tồn tại");
    if (order.userId !== userId) throw new BadRequestError("Đơn hàng không thuộc về bạn");
    if (order.status !== "COMPLETED") {
      throw new BadRequestError("Chỉ có thể đánh giá đơn hàng đã hoàn thành");
    }

    // 2. Product must be in the order
    const productInOrder = order.items.some(
      (item) => item.variant.productId === data.productId
    );
    if (!productInOrder) {
      throw new BadRequestError("Sản phẩm không có trong đơn hàng này");
    }

    // 3. Check duplicate
    const existing = await prisma.review.findUnique({
      where: {
        userId_productId_orderId: {
          userId,
          productId: data.productId,
          orderId: data.orderId,
        },
      },
    });
    if (existing) throw new BadRequestError("Bạn đã đánh giá sản phẩm này rồi");

    return prisma.review.create({
      data: {
        userId,
        productId: data.productId,
        orderId: data.orderId,
        rating: data.rating,
        comment: data.comment || null,
      },
      include: {
        user: { include: { profile: true } },
        product: true,
      },
    });
  }

  /** Get all reviews for a product (public) */
  async getProductReviews(productId: string, page = 1, limit = 20) {
    const skip = (page - 1) * limit;

    const [reviews, total] = await Promise.all([
      prisma.review.findMany({
        where: { productId },
        include: { user: { include: { profile: true } } },
        orderBy: { createdAt: "desc" },
        skip,
        take: limit,
      }),
      prisma.review.count({ where: { productId } }),
    ]);

    // Average rating
    const agg = await prisma.review.aggregate({
      where: { productId },
      _avg: { rating: true },
      _count: { rating: true },
    });

    return {
      reviews: reviews.map((r) => ({
        id: r.id,
        rating: r.rating,
        comment: r.comment,
        createdAt: r.createdAt,
        user: {
          id: r.user.id,
          fullName: r.user.profile?.fullName || "Ẩn danh",
          avatarUrl: r.user.profile?.avatarUrl,
        },
      })),
      averageRating: agg._avg.rating || 0,
      totalReviews: agg._count.rating,
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    };
  }

  /** Get reviews the user has submitted for a specific order */
  async getOrderReviews(orderId: string, userId: string) {
    const order = await prisma.shopOrder.findUnique({ where: { id: orderId } });
    if (!order) throw new NotFoundError("Đơn hàng không tồn tại");
    if (order.userId !== userId) throw new BadRequestError("Đơn hàng không thuộc về bạn");

    return prisma.review.findMany({
      where: { orderId, userId },
      include: { product: true },
      orderBy: { createdAt: "desc" },
    });
  }
}
