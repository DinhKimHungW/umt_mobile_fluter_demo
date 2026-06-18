import { z } from "zod";

export const addToCartSchema = z.object({
  variantId: z.string().uuid("Variant ID không hợp lệ"),
  quantity: z.number().int().min(1, "Số lượng tối thiểu là 1"),
});

export const updateCartItemSchema = z.object({
  quantity: z.number().int().min(0, "Số lượng không được âm"),
});

export const shopCheckoutSchema = z.object({
  paymentMethod: z.enum(["BANKING", "E_WALLET", "CASH"]),
});

export const createReviewSchema = z.object({
  productId: z.string().uuid("Product ID không hợp lệ"),
  orderId: z.string().uuid("Order ID không hợp lệ"),
  rating: z.number().int().min(1, "Đánh giá tối thiểu 1 sao").max(5, "Đánh giá tối đa 5 sao"),
  comment: z.string().max(300, "Bình luận tối đa 300 ký tự").optional(),
});
