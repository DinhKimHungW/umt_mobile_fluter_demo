import { Request, Response, NextFunction } from "express";
import { ForbiddenError } from "../utils/errors";
import { Role } from "@prisma/client";

export function authorize(...allowedRoles: Role[]) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    if (!req.user) {
      throw new ForbiddenError();
    }
    if (!allowedRoles.includes(req.user.role as Role)) {
      throw new ForbiddenError();
    }
    next();
  };
}
