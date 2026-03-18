import { z } from "zod";

// BR-01: Chỉ cho phép email domain @umt.edu.vn hoặc @st.umt.edu.vn
const emailDomainRegex = /^[a-zA-Z0-9._%+-]+@(st\.)?umt\.edu\.vn$/;

const passwordSchema = z
  .string({ required_error: "Vui lòng nhập mật khẩu" })
  .min(8, "Mật khẩu tối thiểu 8 ký tự")
  .max(64, "Mật khẩu tối đa 64 ký tự")
  .regex(/[a-z]/, "Mật khẩu phải chứa ít nhất 1 chữ thường (a-z)")
  .regex(/[A-Z]/, "Mật khẩu phải chứa ít nhất 1 chữ hoa (A-Z)")
  .regex(/[0-9]/, "Mật khẩu phải chứa ít nhất 1 chữ số (0-9)")
  .regex(/[^a-zA-Z0-9]/, "Mật khẩu phải chứa ít nhất 1 ký tự đặc biệt (!@#$...)");

export const registerSchema = z.object({
  email: z
    .string({ required_error: "Vui lòng nhập email" })
    .min(1, "Email không được để trống")
    .email("Email không đúng định dạng (ví dụ: ten@umt.edu.vn)")
    .regex(emailDomainRegex, "Chỉ cho phép email @umt.edu.vn hoặc @st.umt.edu.vn"),
  password: passwordSchema,
  fullName: z
    .string({ required_error: "Vui lòng nhập họ tên" })
    .min(2, "Họ tên phải có ít nhất 2 ký tự")
    .max(100, "Họ tên tối đa 100 ký tự"),
});

export const loginSchema = z.object({
  email: z
    .string({ required_error: "Vui lòng nhập email" })
    .min(1, "Email không được để trống")
    .email("Email không đúng định dạng"),
  password: z
    .string({ required_error: "Vui lòng nhập mật khẩu" })
    .min(1, "Mật khẩu không được để trống"),
});

export const updateProfileSchema = z.object({
  fullName: z.string().min(2, "Họ tên phải có ít nhất 2 ký tự").optional(),
  studentId: z.string().optional(),
  phoneNumber: z.string()
    .regex(/^(0[0-9]{9})?$/, "Số điện thoại không hợp lệ (10 chữ số, bắt đầu bằng 0)")
    .optional().or(z.literal("")),
  avatarUrl: z.string().url("URL ảnh đại diện không hợp lệ").optional().or(z.literal("")),
});

export const forgotPasswordSchema = z.object({
  email: z
    .string({ required_error: "Vui lòng nhập email" })
    .min(1, "Email không được để trống")
    .email("Email không đúng định dạng"),
});

export const resetPasswordSchema = z.object({
  email: z.string().email("Email không đúng định dạng"),
  code: z.string().length(6, "Mã xác nhận phải đúng 6 chữ số"),
  newPassword: passwordSchema,
});
