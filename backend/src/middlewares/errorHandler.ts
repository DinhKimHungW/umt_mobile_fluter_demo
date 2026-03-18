import { Request, Response, NextFunction } from "express";
import { AppError } from "../utils/errors";
import { ZodError } from "zod";

export function errorHandler(
  err: Error,
  _req: Request,
  res: Response,
  _next: NextFunction
): void {
  // Zod validation errors
  if (err instanceof ZodError) {
    const fieldErrors = err.errors.map((e) => ({
      field: e.path.join("."),
      message: e.message,
    }));
    // Build user-friendly summary from first errors
    const summary = fieldErrors.map((e) => e.message).join(". ");
    res.status(400).json({
      success: false,
      message: summary || "Vui lòng kiểm tra lại thông tin nhập",
      errors: fieldErrors,
    });
    return;
  }

  // Operational / known errors
  if (err instanceof AppError) {
    res.status(err.statusCode).json({
      success: false,
      message: err.message,
    });
    return;
  }

  // Unknown errors
  console.error("💥 Unexpected error:", err);
  res.status(500).json({
    success: false,
    message: "Internal Server Error",
  });
}
