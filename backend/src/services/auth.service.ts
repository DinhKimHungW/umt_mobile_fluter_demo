import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import prisma from "../config/database";
import { env } from "../config/env";
import {
  BadRequestError,
  ConflictError,
  NotFoundError,
  UnauthorizedError,
} from "../utils/errors";

// In-memory OTP store: email -> { code, expiresAt }
const resetCodes = new Map<string, { code: string; expiresAt: number }>();
const OTP_EXPIRY_MS = 10 * 60 * 1000; // 10 minutes

export class AuthService {
  /**
   * Register — BR-01 (email domain), BR-02 (bcrypt hash)
   */
  async register(email: string, password: string, fullName: string) {
    const existing = await prisma.user.findUnique({ where: { email } });
    if (existing) {
      throw new ConflictError("Email đã được đăng ký");
    }

    const passwordHash = await bcrypt.hash(password, 10);

    const user = await prisma.user.create({
      data: {
        email,
        passwordHash,
        profile: {
          create: { fullName },
        },
        cart: {
          create: {},
        },
      },
      include: { profile: true },
    });

    const token = this.generateToken(user.id, user.role);
    return {
      token,
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
        fullName: user.profile?.fullName,
      },
    };
  }

  /**
   * Login
   */
  async login(email: string, password: string) {
    const user = await prisma.user.findUnique({
      where: { email },
      include: { profile: true },
    });
    if (!user) {
      throw new UnauthorizedError("Sai email hoặc mật khẩu");
    }
    if (!user.isActive) {
      throw new UnauthorizedError("Tài khoản đã bị khóa");
    }

    const isMatch = await bcrypt.compare(password, user.passwordHash);
    if (!isMatch) {
      throw new UnauthorizedError("Sai email hoặc mật khẩu");
    }

    const token = this.generateToken(user.id, user.role);
    return {
      token,
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
        fullName: user.profile?.fullName,
      },
    };
  }

  private generateToken(userId: string, role: string): string {
    return jwt.sign({ userId, role }, env.JWT_SECRET, {
      expiresIn: env.JWT_EXPIRES_IN as string,
    } as jwt.SignOptions);
  }

  async forgotPassword(email: string) {
    const user = await prisma.user.findUnique({ where: { email } });
    if (!user) throw new NotFoundError("Email không tồn tại trong hệ thống");
    if (!user.isActive) throw new BadRequestError("Tài khoản đã bị khóa");

    const code = String(Math.floor(100000 + Math.random() * 900000));
    resetCodes.set(email.toLowerCase(), { code, expiresAt: Date.now() + OTP_EXPIRY_MS });

    console.log(`[RESET PASSWORD] Code for ${email}: ${code}`);

    return { message: "Mã xác nhận đã được gửi đến email của bạn", code };
  }

  async resetPassword(email: string, code: string, newPassword: string) {
    const entry = resetCodes.get(email.toLowerCase());
    if (!entry) throw new BadRequestError("Không tìm thấy mã xác nhận. Vui lòng yêu cầu lại");
    if (Date.now() > entry.expiresAt) {
      resetCodes.delete(email.toLowerCase());
      throw new BadRequestError("Mã xác nhận đã hết hạn. Vui lòng yêu cầu lại");
    }
    if (entry.code !== code) throw new BadRequestError("Mã xác nhận không đúng");

    const user = await prisma.user.findUnique({ where: { email } });
    if (!user) throw new NotFoundError("Email không tồn tại");

    const passwordHash = await bcrypt.hash(newPassword, 10);
    await prisma.user.update({ where: { id: user.id }, data: { passwordHash } });
    resetCodes.delete(email.toLowerCase());

    return { message: "Đổi mật khẩu thành công" };
  }
}

export class UserService {
  async getProfile(userId: string) {
    const user = await prisma.user.findUnique({
      where: { id: userId },
      include: { profile: true },
    });
    if (!user) throw new NotFoundError("Người dùng không tồn tại");
    return {
      id: user.id,
      email: user.email,
      role: user.role,
      isActive: user.isActive,
      profile: user.profile,
    };
  }

  async updateProfile(
    userId: string,
    data: { fullName?: string; studentId?: string; phoneNumber?: string; avatarUrl?: string }
  ) {
    const user = await prisma.user.findUnique({
      where: { id: userId },
      include: { profile: true },
    });
    if (!user) throw new NotFoundError("Người dùng không tồn tại");

    if (!user.profile) {
      return prisma.profile.create({
        data: { userId, ...data },
      });
    }

    return prisma.profile.update({
      where: { userId },
      data,
    });
  }
}
