import { z } from "zod";

export const updateOrderStatusSchema = z.object({
  status: z.enum(["PREPARING", "READY", "COMPLETED"], {
    errorMap: () => ({ message: "Trạng thái phải là PREPARING, READY hoặc COMPLETED" }),
  }),
});

export const scanQrSchema = z.object({
  qrCode: z.string().min(1, "Mã QR không được để trống"),
});

export const toggleSoldOutSchema = z.object({
  isSoldOut: z.boolean(),
});
