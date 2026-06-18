import { z } from "zod";

export const createCategorySchema = z.object({
  name: z.string().min(1, "Tên danh mục không được để trống"),
  description: z.string().optional(),
});

export const updateCategorySchema = z.object({
  name: z.string().min(1).optional(),
  description: z.string().optional(),
});

export const createProductSchema = z.object({
  categoryId: z.string().uuid("Vui lòng chọn danh mục"),
  name: z.string().min(1, "Tên sản phẩm không được để trống").max(200, "Tên sản phẩm tối đa 200 ký tự"),
  description: z.string().max(2000, "Mô tả tối đa 2000 ký tự").optional(),
  basePrice: z.number({ required_error: "Vui lòng nhập giá" }).min(0, "Giá không được âm"),
  imageUrl: z.string().optional(),
  stockQuantity: z.number().int().min(0, "Tồn kho không được âm").optional(),
  expiryDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Ngày hết hạn phải có định dạng YYYY-MM-DD").optional().nullable(),
  variants: z
    .array(
      z.object({
        size: z.string().optional(),
        color: z.string().optional(),
        priceModifier: z.number().default(0),
        stockQuantity: z.number().int().min(0, "Tồn kho biến thể không được âm").default(0),
        expiryDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "HSD biến thể phải có định dạng YYYY-MM-DD").optional().nullable(),
      })
    )
    .optional(),
});

export const updateProductSchema = z.object({
  categoryId: z.string().uuid("Danh mục không hợp lệ").optional(),
  name: z.string().min(1, "Tên sản phẩm không được để trống").max(200, "Tên sản phẩm tối đa 200 ký tự").optional(),
  description: z.string().max(2000, "Mô tả tối đa 2000 ký tự").optional(),
  basePrice: z.number().min(0, "Giá không được âm").optional(),
  imageUrl: z.string().optional().or(z.literal("")),
  isActive: z.boolean().optional(),
  stockQuantity: z.number().int().min(0, "Tồn kho không được âm").optional(),
  expiryDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Ngày hết hạn phải có định dạng YYYY-MM-DD").optional().nullable(),
  variants: z
    .array(
      z.object({
        size: z.string().optional(),
        color: z.string().optional(),
        priceModifier: z.number().default(0),
        stockQuantity: z.number().int().min(0, "Tồn kho biến thể không được âm").default(0),
        expiryDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "HSD biến thể phải có định dạng YYYY-MM-DD").optional().nullable(),
      })
    )
    .optional(),
});

export const restockSchema = z.object({
  variantId: z.string().uuid("Biến thể không hợp lệ"),
  quantity: z.number().int().min(1, "Số lượng nhập thêm phải >= 1"),
  expiryDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "HSD phải có định dạng YYYY-MM-DD").optional().nullable(),
});

export const createDishSchema = z.object({
  name: z.string().min(1, "Tên món không được để trống"),
  description: z.string().optional(),
  price: z.number().min(0, "Giá không được âm"),
  imageUrl: z.string().url().optional(),
});

export const updateDishSchema = z.object({
  name: z.string().min(1).optional(),
  description: z.string().optional(),
  price: z.number().min(0).optional(),
  imageUrl: z.string().url().optional(),
  isActive: z.boolean().optional(),
});

export const createMenuDaySchema = z.object({
  date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Ngày phải có định dạng YYYY-MM-DD"),
  dishIds: z.array(z.string().uuid()).min(1, "Cần ít nhất 1 món"),
});

export const createMenuWeekSchema = z.object({
  weekData: z
    .array(
      z.object({
        date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, "Ngày phải có định dạng YYYY-MM-DD"),
        dishIds: z.array(z.string().uuid()),
      })
    )
    .min(1, "Cần ít nhất 1 ngày"),
});

export const updateMenuDaySchema = z.object({
  dishIds: z.array(z.string().uuid()),
});

export const updateUserRoleSchema = z.object({
  role: z.enum(["CUSTOMER", "CANTEEN_STAFF", "ADMIN"]),
});

export const updateUserStatusSchema = z.object({
  isActive: z.boolean(),
});

export const createBannerSchema = z.object({
  title: z.string().min(1, "Tiêu đề không được để trống"),
  imageUrl: z.string().url("URL hình ảnh không hợp lệ"),
  link: z.string().url().optional(),
  isActive: z.boolean().default(true),
});

export const updateBannerSchema = z.object({
  title: z.string().min(1).optional(),
  imageUrl: z.string().url().optional(),
  link: z.string().url().optional(),
  isActive: z.boolean().optional(),
});

export const updateConfigSchema = z.object({
  value: z.string().min(1, "Giá trị không được để trống"),
});

export const revenueQuerySchema = z.object({
  startDate: z.string().optional(),
  endDate: z.string().optional(),
  type: z.enum(["shop", "canteen", "all"]).optional(),
});
