import { z } from "zod";

export const createCanteenOrderSchema = z.object({
  pickupSlotId: z.string().uuid("Slot ID không hợp lệ"),
  date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Ngày phải có định dạng YYYY-MM-DD"),
  items: z
    .array(
      z.object({
        dishId: z.string().uuid("Dish ID không hợp lệ"),
        quantity: z.number().int().min(1, "Số lượng tối thiểu là 1"),
      })
    )
    .min(1, "Phải có ít nhất 1 món"),
});

export const cancelOrderSchema = z.object({
  reason: z.string().optional(),
});
