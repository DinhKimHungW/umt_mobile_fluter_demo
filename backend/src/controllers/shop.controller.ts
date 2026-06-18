import { Request, Response, NextFunction } from "express";
import { ShopService, CartService, ReviewService } from "../services/shop.service";

const shopService = new ShopService();
const cartService = new CartService();
const reviewService = new ReviewService();

export class ShopController {
  async getActiveBanners(_req: Request, res: Response, next: NextFunction) {
    try {
      const data = await shopService.getActiveBanners();
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getCategories(_req: Request, res: Response, next: NextFunction) {
    try {
      const data = await shopService.getCategories();
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getProducts(req: Request, res: Response, next: NextFunction) {
    try {
      const { page, limit, categoryId, search, sortBy } = req.query;
      const data = await shopService.getProducts({
        page: page ? parseInt(page as string) : undefined,
        limit: limit ? parseInt(limit as string) : undefined,
        categoryId: categoryId as string,
        search: search as string,
        sortBy: sortBy as string,
      });
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getProductById(req: Request, res: Response, next: NextFunction) {
    try {
      const data = await shopService.getProductById(req.params.id);
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getFeaturedProducts(req: Request, res: Response, next: NextFunction) {
    try {
      const limit = req.query.limit ? parseInt(req.query.limit as string) : 10;
      const data = await shopService.getFeaturedProducts(limit);
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }
}

export class CartController {
  async addToCart(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const { variantId, quantity } = req.body;
      const data = await cartService.addToCart(userId, variantId, quantity);
      res.status(201).json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getCart(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const data = await cartService.getCart(userId);
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async updateCartItem(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const { quantity } = req.body;
      const data = await cartService.updateCartItem(userId, req.params.itemId, quantity);
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async removeCartItem(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const data = await cartService.removeCartItem(userId, req.params.itemId);
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async checkout(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const { paymentMethod } = req.body;
      const data = await cartService.checkout(userId, paymentMethod);
      res.status(201).json({
        success: true,
        message: "Đặt hàng thành công",
        data,
      });
    } catch (err) {
      next(err);
    }
  }
}

export class ReviewController {
  async createReview(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const data = await reviewService.createReview(userId, req.body);
      res.status(201).json({ success: true, message: "Đánh giá thành công", data });
    } catch (err) {
      next(err);
    }
  }

  async getProductReviews(req: Request, res: Response, next: NextFunction) {
    try {
      const { page, limit } = req.query;
      const data = await reviewService.getProductReviews(
        req.params.id,
        page ? parseInt(page as string) : 1,
        limit ? parseInt(limit as string) : 20
      );
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }

  async getOrderReviews(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const data = await reviewService.getOrderReviews(req.params.orderId, userId);
      res.json({ success: true, data });
    } catch (err) {
      next(err);
    }
  }
}
