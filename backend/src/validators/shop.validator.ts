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
