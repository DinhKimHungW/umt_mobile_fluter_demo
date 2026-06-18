import {
  PrismaClient,
  Role,
  ShopOrderStatus,
  CanteenOrderStatus,
  PaymentMethod,
} from "@prisma/client";
import bcrypt from "bcrypt";
import { randomUUID } from "crypto";

const prisma = new PrismaClient();

function qr() {
  return `QR-${randomUUID().slice(0, 8).toUpperCase()}`;
}

function daysAgo(n: number): Date {
  const d = new Date();
  d.setDate(d.getDate() - n);
  d.setHours(0, 0, 0, 0);
  return d;
}

function daysFromNow(n: number): Date {
  const d = new Date();
  d.setDate(d.getDate() + n);
  d.setHours(0, 0, 0, 0);
  return d;
}

async function main() {
  console.log("🗑️  Clearing old data...");
  await prisma.canteenOrderItem.deleteMany();
  await prisma.canteenOrder.deleteMany();
  await prisma.review.deleteMany();
  await prisma.shopOrderItem.deleteMany();
  await prisma.shopOrder.deleteMany();
  await prisma.cartItem.deleteMany();
  await prisma.cart.deleteMany();
  await prisma.menuDayDish.deleteMany();
  await prisma.menuDay.deleteMany();
  await prisma.stockBatch.deleteMany();
  await prisma.productVariant.deleteMany();
  await prisma.product.deleteMany();
  await prisma.category.deleteMany();
  await prisma.dish.deleteMany();
  await prisma.pickupSlot.deleteMany();
  await prisma.banner.deleteMany();
  await prisma.profile.deleteMany();
  await prisma.user.deleteMany();
  await prisma.systemConfig.deleteMany();

  // ─── System Config ───
  console.log("⚙️  System config...");
  await prisma.systemConfig.create({
    data: { key: "CANTEEN_CUTOFF_TIME", value: "12:00" },
  });

  // ─── Users ───
  console.log("👤 Users...");
  const pw = await bcrypt.hash("Admin@123", 10);
  const staffPw = await bcrypt.hash("Staff@123", 10);
  const custPw = await bcrypt.hash("User@123", 10);

  const admin = await prisma.user.create({
    data: {
      email: "admin@umt.edu.vn",
      passwordHash: pw,
      role: Role.ADMIN,
      profile: { create: { fullName: "System Admin", phoneNumber: "0901000001" } },
    },
  });

  const staff = await prisma.user.create({
    data: {
      email: "staff@umt.edu.vn",
      passwordHash: staffPw,
      role: Role.CANTEEN_STAFF,
      profile: { create: { fullName: "Nguyễn Văn Tâm", phoneNumber: "0901000002" } },
    },
  });

  const customers: string[] = [];
  const studentNames = [
    { name: "Trần Minh Quân", sid: "22IT001", email: "quan.tran@umt.edu.vn" },
    { name: "Lê Thị Hồng Nhung", sid: "22IT002", email: "nhung.le@umt.edu.vn" },
    { name: "Phạm Đức Anh", sid: "22IT003", email: "anh.pham@umt.edu.vn" },
    { name: "Nguyễn Thùy Linh", sid: "23BA004", email: "linh.nguyen@umt.edu.vn" },
    { name: "Võ Hoàng Nam", sid: "23IT005", email: "nam.vo@umt.edu.vn" },
    { name: "Huỳnh Mai Phương", sid: "21IT006", email: "phuong.huynh@umt.edu.vn" },
    { name: "Đỗ Quốc Bảo", sid: "22CS007", email: "bao.do@umt.edu.vn" },
    { name: "Bùi Ngọc Hân", sid: "23IT008", email: "han.bui@umt.edu.vn" },
  ];
  for (const s of studentNames) {
    const u = await prisma.user.create({
      data: {
        email: s.email,
        passwordHash: custPw,
        role: Role.CUSTOMER,
        profile: {
          create: {
            fullName: s.name,
            studentId: s.sid,
            phoneNumber: `090${Math.floor(1000000 + Math.random() * 9000000)}`,
          },
        },
      },
    });
    customers.push(u.id);
  }

  // ─── Pickup Slots ───
  console.log("⏰ Pickup slots...");
  const slotsData = [
    { startTime: "10:30", endTime: "11:00", maxCapacity: 20 },
    { startTime: "11:00", endTime: "11:30", maxCapacity: 30 },
    { startTime: "11:30", endTime: "12:00", maxCapacity: 30 },
    { startTime: "12:00", endTime: "12:30", maxCapacity: 30 },
    { startTime: "12:30", endTime: "13:00", maxCapacity: 20 },
    { startTime: "13:00", endTime: "13:30", maxCapacity: 15 },
  ];
  const slots: string[] = [];
  for (const s of slotsData) {
    const sl = await prisma.pickupSlot.create({ data: s });
    slots.push(sl.id);
  }

  // ─── Categories ───
  console.log("📂 Categories...");
  // Danh mục mặc định – không được xoá, dùng để chứa sản phẩm khi danh mục gốc bị xoá
  const catDefault = await prisma.category.create({
    data: { name: "Chưa phân loại", description: "Danh mục mặc định cho sản phẩm chưa phân loại" },
  });
  const catDongPhuc = await prisma.category.create({
    data: { name: "Đồng phục", description: "Đồng phục chính thức UMT" },
  });
  const catSoTay = await prisma.category.create({
    data: { name: "Văn phòng phẩm", description: "Sổ tay, bút viết, dụng cụ học tập" },
  });
  const catDoUong = await prisma.category.create({
    data: { name: "Đồ uống", description: "Nước giải khát, nước đóng chai" },
  });
  const catAnVat = await prisma.category.create({
    data: { name: "Ăn vặt", description: "Snack, bánh kẹo các loại" },
  });
  const catPhuKien = await prisma.category.create({
    data: { name: "Phụ kiện", description: "Balo, túi xách, phụ kiện thời trang" },
  });
  const catLuuNiem = await prisma.category.create({
    data: { name: "Quà lưu niệm", description: "Quà tặng thương hiệu UMT" },
  });

  // ─── Products ───
  console.log("📦 Products...");

  // Helper: create product with variants
  async function createProduct(data: {
    name: string;
    description?: string;
    basePrice: number;
    imageUrl?: string;
    categoryId: string;
    expiryDate?: Date | null;
    variants: { size?: string; color?: string; priceModifier?: number; stockQuantity: number; expiryDate?: Date | null }[];
  }) {
    const globalExpiry = data.expiryDate ?? null;
    return prisma.product.create({
      data: {
        name: data.name,
        description: data.description,
        basePrice: data.basePrice,
        imageUrl: data.imageUrl,
        categoryId: data.categoryId,
        variants: {
          create:
            data.variants.length > 0
              ? data.variants.map((v) => ({
                  size: v.size,
                  color: v.color,
                  priceModifier: v.priceModifier ?? 0,
                  stockQuantity: v.stockQuantity,
                  stockBatches: v.stockQuantity > 0
                    ? {
                        create: [{
                          quantity: v.stockQuantity,
                          expiryDate: v.expiryDate !== undefined ? v.expiryDate : globalExpiry,
                        }],
                      }
                    : undefined,
                }))
              : [{ stockQuantity: 0 }],
        },
      },
      include: { variants: true },
    });
  }

  // ── Đồng phục ──
  const aoThunUMT = await createProduct({
    name: "Áo thun UMT",
    description: "Áo thun đồng phục UMT chất liệu cotton cao cấp, logo thêu tinh xảo",
    basePrice: 120000,
    imageUrl: "https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400",
    categoryId: catDongPhuc.id,
    variants: [
      { size: "S", color: "Trắng", priceModifier: 0, stockQuantity: 25 },
      { size: "M", color: "Trắng", priceModifier: 0, stockQuantity: 40 },
      { size: "L", color: "Trắng", priceModifier: 0, stockQuantity: 35 },
      { size: "XL", color: "Trắng", priceModifier: 10000, stockQuantity: 20 },
      { size: "M", color: "Xanh navy", priceModifier: 0, stockQuantity: 30 },
      { size: "L", color: "Xanh navy", priceModifier: 0, stockQuantity: 25 },
    ],
  });

  const aoPoloUMT = await createProduct({
    name: "Áo Polo UMT",
    description: "Áo polo có cổ, form dáng thanh lịch phù hợp đi học và sự kiện",
    basePrice: 180000,
    imageUrl: "https://images.unsplash.com/photo-1625910513413-5fc65faa1ed7?w=400",
    categoryId: catDongPhuc.id,
    variants: [
      { size: "S", color: "Xanh navy", priceModifier: 0, stockQuantity: 15 },
      { size: "M", color: "Xanh navy", priceModifier: 0, stockQuantity: 30 },
      { size: "L", color: "Xanh navy", priceModifier: 0, stockQuantity: 25 },
      { size: "XL", color: "Xanh navy", priceModifier: 10000, stockQuantity: 10 },
    ],
  });

  await createProduct({
    name: "Áo khoác gió UMT",
    description: "Áo khoác gió chống nước, in logo UMT, có mũ trùm tiện lợi",
    basePrice: 280000,
    imageUrl: "https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=400",
    categoryId: catDongPhuc.id,
    variants: [
      { size: "M", color: "Đen", priceModifier: 0, stockQuantity: 20 },
      { size: "L", color: "Đen", priceModifier: 0, stockQuantity: 18 },
      { size: "XL", color: "Đen", priceModifier: 15000, stockQuantity: 12 },
    ],
  });

  await createProduct({
    name: "Quần tây UMT",
    description: "Quần tây đồng phục, vải kaki mềm, thoáng mát",
    basePrice: 200000,
    imageUrl: "https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=400",
    categoryId: catDongPhuc.id,
    variants: [
      { size: "28", stockQuantity: 15 },
      { size: "29", stockQuantity: 20 },
      { size: "30", stockQuantity: 30 },
      { size: "31", stockQuantity: 20 },
      { size: "32", stockQuantity: 15 },
    ],
  });

  // ── Văn phòng phẩm (Không hạn sử dụng) ──
  const soTayUMT = await createProduct({
    name: "Sổ tay UMT",
    description: "Sổ tay bìa cứng logo UMT, 200 trang giấy trắng dày dặn, không có hạn sử dụng",
    basePrice: 45000,
    imageUrl: "https://images.unsplash.com/photo-1531346878377-a5be20888e57?w=400",
    categoryId: catSoTay.id,
    expiryDate: null,
    variants: [{ stockQuantity: 100 }],
  });

  await createProduct({
    name: "Bút bi UMT (hộp 12 cây)",
    description: "Bút bi mực xanh, in logo UMT, viết trơn mượt. Sản phẩm không có hạn sử dụng",
    basePrice: 36000,
    imageUrl: "https://images.unsplash.com/photo-1585336261022-680e295ce3fe?w=400",
    categoryId: catSoTay.id,
    expiryDate: null,
    variants: [
      { color: "Xanh", stockQuantity: 80 },
      { color: "Đen", stockQuantity: 60 },
      { color: "Đỏ", stockQuantity: 40 },
    ],
  });

  await createProduct({
    name: "Bình nước giữ nhiệt UMT",
    description: "Bình giữ nhiệt inox 500ml, khắc logo UMT, giữ nóng 12h - lạnh 24h. Không hạn sử dụng",
    basePrice: 195000,
    imageUrl: "https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=400",
    categoryId: catSoTay.id,
    expiryDate: null,
    variants: [
      { color: "Bạc", stockQuantity: 25 },
      { color: "Đen", stockQuantity: 30 },
      { color: "Xanh navy", stockQuantity: 20 },
    ],
  });

  await createProduct({
    name: "Folder đựng tài liệu UMT",
    description: "Folder nhựa PP trong suốt, in logo UMT, đựng giấy A4. Không hạn sử dụng",
    basePrice: 15000,
    imageUrl: "https://images.unsplash.com/photo-1586281380349-632531db7ed4?w=400",
    categoryId: catSoTay.id,
    expiryDate: null,
    variants: [{ stockQuantity: 200 }],
  });

  // ── Đồ uống (Có hạn sử dụng) ──
  const cocaCola = await createProduct({
    name: "Coca Cola lon 330ml",
    description: "Nước giải khát có gas Coca Cola. Có hạn sử dụng",
    basePrice: 12000,
    imageUrl: "https://images.unsplash.com/photo-1629203851122-3726ecdf080e?w=400",
    categoryId: catDoUong.id,
    expiryDate: daysFromNow(180),
    variants: [{ stockQuantity: 120 }],
  });

  const pepsi = await createProduct({
    name: "Pepsi lon 330ml",
    description: "Nước ngọt có gas Pepsi, sảng khoái mọi lúc",
    basePrice: 12000,
    imageUrl: "https://images.unsplash.com/photo-1553456558-aff63285bdd1?w=400",
    categoryId: catDoUong.id,
    expiryDate: daysFromNow(180),
    variants: [{ stockQuantity: 100 }],
  });

  await createProduct({
    name: "Trà xanh Không Độ",
    description: "Trà xanh Không Độ 500ml, thanh mát tự nhiên",
    basePrice: 10000,
    imageUrl: "https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400",
    categoryId: catDoUong.id,
    expiryDate: daysFromNow(120),
    variants: [{ stockQuantity: 80 }],
  });

  await createProduct({
    name: "Nước suối Aquafina 500ml",
    description: "Nước tinh khiết Aquafina, an toàn cho sức khỏe",
    basePrice: 7000,
    imageUrl: "https://images.unsplash.com/photo-1560023907-5f339617ea30?w=400",
    categoryId: catDoUong.id,
    expiryDate: daysFromNow(365),
    variants: [{ stockQuantity: 200 }],
  });

  await createProduct({
    name: "Cà phê sữa Highlands lon 235ml",
    description: "Cà phê sữa đá Highlands Coffee, năng lượng cho ngày dài học tập",
    basePrice: 18000,
    imageUrl: "https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400",
    categoryId: catDoUong.id,
    expiryDate: daysFromNow(90),
    variants: [{ stockQuantity: 60 }],
  });

  await createProduct({
    name: "Sữa tươi TH True Milk 180ml",
    description: "Sữa tươi tiệt trùng TH True Milk, bổ sung canxi",
    basePrice: 8000,
    imageUrl: "https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400",
    categoryId: catDoUong.id,
    expiryDate: daysFromNow(30),
    variants: [
      { size: "Không đường", stockQuantity: 50 },
      { size: "Có đường", stockQuantity: 50 },
      { size: "Dâu", stockQuantity: 30 },
    ],
  });

  // sản phẩm đồ uống hết hạn
  await createProduct({
    name: "Nước cam ép Twister 350ml",
    description: "Nước cam ép Twister, vị cam tươi ngon. ĐÃ HẾT HẠN",
    basePrice: 13000,
    imageUrl: "https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?w=400",
    categoryId: catDoUong.id,
    expiryDate: daysAgo(5), // hết hạn 5 ngày trước
    variants: [{ stockQuantity: 15 }],
  });

  // ── Ăn vặt (Có hạn sử dụng) ──
  const banhTrang = await createProduct({
    name: "Bánh tráng trộn",
    description: "Bánh tráng trộn tôm khô, đậu phộng, xoài xanh - đặc sản UMT",
    basePrice: 20000,
    imageUrl: "https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400",
    categoryId: catAnVat.id,
    expiryDate: daysFromNow(7),
    variants: [
      { size: "Nhỏ", priceModifier: 0, stockQuantity: 40 },
      { size: "Lớn", priceModifier: 10000, stockQuantity: 25 },
    ],
  });

  await createProduct({
    name: "Mì tôm Hảo Hảo (lốc 5 gói)",
    description: "Mì tôm chua cay Hảo Hảo, bạn thân của sinh viên",
    basePrice: 22000,
    imageUrl: "https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=400",
    categoryId: catAnVat.id,
    expiryDate: daysFromNow(240),
    variants: [
      { size: "Tôm chua cay", stockQuantity: 50 },
      { size: "Lẩu Thái", stockQuantity: 30 },
    ],
  });

  await createProduct({
    name: "Snack Oishi tôm cay",
    description: "Snack giòn rụm vị tôm cay Oishi 40g",
    basePrice: 8000,
    imageUrl: "https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=400",
    categoryId: catAnVat.id,
    expiryDate: daysFromNow(150),
    variants: [{ stockQuantity: 100 }],
  });

  await createProduct({
    name: "Kẹo dẻo Haribo gói 80g",
    description: "Kẹo dẻo trái cây Haribo nhập khẩu Đức",
    basePrice: 25000,
    imageUrl: "https://images.unsplash.com/photo-1582058091505-f87a2e55a40f?w=400",
    categoryId: catAnVat.id,
    expiryDate: daysFromNow(300),
    variants: [{ stockQuantity: 45 }],
  });

  await createProduct({
    name: "Bánh quy Oreo hộp 133g",
    description: "Bánh quy socola nhân kem vani Oreo",
    basePrice: 30000,
    imageUrl: "https://images.unsplash.com/photo-1590080875515-8a3a8dc5735e?w=400",
    categoryId: catAnVat.id,
    expiryDate: daysFromNow(200),
    variants: [{ stockQuantity: 35 }],
  });

  // sản phẩm hết hàng
  await createProduct({
    name: "Khô bò miếng 50g",
    description: "Khô bò miếng gia vị đặc biệt, premium snack (HẾT HÀNG)",
    basePrice: 45000,
    imageUrl: "https://images.unsplash.com/photo-1551024601-bec78aea704b?w=400",
    categoryId: catAnVat.id,
    expiryDate: daysFromNow(60),
    variants: [{ stockQuantity: 0 }],
  });

  // ── Phụ kiện (Không hạn sử dụng) ──
  const baloUMT = await createProduct({
    name: "Balo UMT cao cấp",
    description: "Balo đa năng chống nước, ngăn laptop 15.6 inch, in logo UMT. Không hạn sử dụng",
    basePrice: 350000,
    imageUrl: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400",
    categoryId: catPhuKien.id,
    expiryDate: null,
    variants: [
      { color: "Đen", stockQuantity: 20 },
      { color: "Xanh navy", stockQuantity: 15 },
    ],
  });

  await createProduct({
    name: "Nón kết UMT",
    description: "Nón kết lưỡi trai thêu logo UMT, chất liệu cotton. Không hạn sử dụng",
    basePrice: 85000,
    imageUrl: "https://images.unsplash.com/photo-1588850561407-ed78c334e67a?w=400",
    categoryId: catPhuKien.id,
    expiryDate: null,
    variants: [
      { color: "Trắng", stockQuantity: 30 },
      { color: "Đen", stockQuantity: 25 },
      { color: "Xanh navy", stockQuantity: 20 },
    ],
  });

  await createProduct({
    name: "Túi tote UMT",
    description: "Túi tote vải canvas in logo UMT, thân thiện môi trường. Không hạn sử dụng",
    basePrice: 65000,
    imageUrl: "https://images.unsplash.com/photo-1594223274512-ad4803739b7c?w=400",
    categoryId: catPhuKien.id,
    expiryDate: null,
    variants: [
      { color: "Trắng", stockQuantity: 40 },
      { color: "Kem", stockQuantity: 35 },
    ],
  });

  await createProduct({
    name: "Dây đeo thẻ UMT",
    description: "Dây đeo thẻ sinh viên có móc, in tên trường. Không hạn sử dụng",
    basePrice: 25000,
    imageUrl: "https://images.unsplash.com/photo-1614252369475-531eba835eb1?w=400",
    categoryId: catPhuKien.id,
    expiryDate: null,
    variants: [
      { color: "Xanh navy", stockQuantity: 100 },
      { color: "Đỏ", stockQuantity: 50 },
    ],
  });

  // ── Quà lưu niệm (Không hạn sử dụng) ──
  await createProduct({
    name: "Ly sứ UMT",
    description: "Ly sứ in logo UMT, dung tích 330ml, phù hợp làm quà tặng. Không hạn sử dụng",
    basePrice: 75000,
    imageUrl: "https://images.unsplash.com/photo-1514228742587-6b1558fcca3d?w=400",
    categoryId: catLuuNiem.id,
    expiryDate: null,
    variants: [
      { color: "Trắng", stockQuantity: 30 },
      { color: "Xanh pastel", stockQuantity: 20 },
    ],
  });

  await createProduct({
    name: "Móc khóa UMT",
    description: "Móc khóa kim loại hình logo UMT, nhỏ gọn tinh tế. Không hạn sử dụng",
    basePrice: 35000,
    imageUrl: "https://images.unsplash.com/photo-1622547748225-3fc4abd2cca0?w=400",
    categoryId: catLuuNiem.id,
    expiryDate: null,
    variants: [
      { color: "Bạc", stockQuantity: 80 },
      { color: "Vàng gold", stockQuantity: 50 },
    ],
  });

  await createProduct({
    name: "Sticker UMT (bộ 10 tấm)",
    description: "Bộ sticker chống nước nhiều mẫu về UMT, dán laptop, bình nước. Không hạn sử dụng",
    basePrice: 20000,
    imageUrl: "https://images.unsplash.com/photo-1558618666-fcd25c85f82e?w=400",
    categoryId: catLuuNiem.id,
    expiryDate: null,
    variants: [{ stockQuantity: 150 }],
  });

  await createProduct({
    name: "Gấu bông mascot UMT",
    description: "Gấu bông mascot chính thức của UMT, size 25cm, quà tặng dễ thương. Không hạn sử dụng",
    basePrice: 150000,
    imageUrl: "https://images.unsplash.com/photo-1559715541-5daf8a0296d0?w=400",
    categoryId: catLuuNiem.id,
    expiryDate: null,
    variants: [{ stockQuantity: 15 }],
  });

  console.log("✅ Created 28 products across 6 categories");

  // ─── Demo: Nhập thêm lô hàng mới (restock) với HSD khác ───
  console.log("📦 Restocking demo (multi-batch expiry)...");

  // Coca Cola: thêm lô mới HSD xa hơn
  const cocaVariant = cocaCola.variants[0];
  await prisma.stockBatch.create({
    data: { variantId: cocaVariant.id, quantity: 50, expiryDate: daysFromNow(365) },
  });
  await prisma.productVariant.update({
    where: { id: cocaVariant.id },
    data: { stockQuantity: { increment: 50 } },
  });

  // Pepsi: thêm lô mới HSD ngắn hơn
  const pepsiVariant = pepsi.variants[0];
  await prisma.stockBatch.create({
    data: { variantId: pepsiVariant.id, quantity: 30, expiryDate: daysFromNow(60) },
  });
  await prisma.productVariant.update({
    where: { id: pepsiVariant.id },
    data: { stockQuantity: { increment: 30 } },
  });

  // Bánh tráng trộn: lô mới HSD dài hơn cho size Lớn
  const banhTrangLon = banhTrang.variants.find((v) => v.size === "Lớn")!;
  await prisma.stockBatch.create({
    data: { variantId: banhTrangLon.id, quantity: 20, expiryDate: daysFromNow(30) },
  });
  await prisma.productVariant.update({
    where: { id: banhTrangLon.id },
    data: { stockQuantity: { increment: 20 } },
  });

  // ─── Dishes (Canteen) ───
  console.log("🍜 Dishes...");
  const dishesData = [
    // Cơm
    { name: "Cơm sườn nướng", description: "Cơm trắng + sườn nướng mật ong + canh + rau", price: 35000, imageUrl: "https://images.unsplash.com/photo-1569058242253-92a9c755a0ec?w=400" },
    { name: "Cơm gà chiên mắm", description: "Cơm trắng + gà chiên mắm tỏi + canh + rau", price: 35000, imageUrl: "https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?w=400" },
    { name: "Cơm thịt kho trứng", description: "Cơm trắng + thịt kho tàu + trứng + dưa cải", price: 30000, imageUrl: "https://images.unsplash.com/photo-1512058564366-18510be2db19?w=400" },
    { name: "Cơm chiên dương châu", description: "Cơm chiên với tôm, lạp xưởng, trứng, rau củ", price: 30000, imageUrl: "https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=400" },
    { name: "Cơm tấm sườn bì chả", description: "Cơm tấm đặc biệt + sườn nướng + bì + chả trứng + nước mắm", price: 40000, imageUrl: "https://images.unsplash.com/photo-1569058242253-92a9c755a0ec?w=400" },
    { name: "Cơm gà xối mỡ", description: "Cơm trắng + gà xối mỡ giòn + nước mắm tỏi ớt + rau", price: 38000, imageUrl: "https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?w=400" },
    // Bún / Phở / Mì
    { name: "Bún bò Huế", description: "Bún bò Huế đặc biệt, nước lèo đậm đà, giò heo, chả cua", price: 40000, imageUrl: "https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=400" },
    { name: "Phở bò", description: "Phở bò tái nạm, nước lèo hầm xương 12h", price: 40000, imageUrl: "https://images.unsplash.com/photo-1503764654157-72d979d9af2f?w=400" },
    { name: "Hủ tiếu nam vang", description: "Hủ tiếu nước trong, tôm + thịt + gan", price: 35000, imageUrl: "https://images.unsplash.com/photo-1555126634-323283e090fa?w=400" },
    { name: "Mì xào bò", description: "Mì xào bò rau cải, thơm lừng", price: 35000, imageUrl: "https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=400" },
    { name: "Bún riêu cua", description: "Bún riêu cua đồng, cà chua, đậu hũ, rau sống", price: 35000, imageUrl: "https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=400" },
    { name: "Bún chả Hà Nội", description: "Bún chả nướng than + nước mắm chua ngọt + rau sống", price: 38000, imageUrl: "https://images.unsplash.com/photo-1555126634-323283e090fa?w=400" },
    { name: "Bún thịt nướng", description: "Bún thịt heo nướng, chả giò, rau sống, nước mắm", price: 35000, imageUrl: "https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=400" },
    { name: "Mì Quảng", description: "Mì Quảng tôm thịt, nước lèo đậm đà, bánh tráng", price: 35000, imageUrl: "https://images.unsplash.com/photo-1555126634-323283e090fa?w=400" },
    // Món nhẹ / Ăn sáng
    { name: "Bánh mì thịt nướng", description: "Bánh mì giòn + thịt nướng + rau sống + nước sốt", price: 20000, imageUrl: "https://images.unsplash.com/photo-1509722747041-616f39b57569?w=400" },
    { name: "Bánh cuốn nóng", description: "Bánh cuốn nhân thịt + mộc nhĩ, chả quế, nước mắm", price: 25000, imageUrl: "https://images.unsplash.com/photo-1562967916-eb82221dfb44?w=400" },
    { name: "Xôi gà", description: "Xôi nếp dẻo + gà xé phay + hành phi + nước mắm", price: 22000, imageUrl: "https://images.unsplash.com/photo-1512058564366-18510be2db19?w=400" },
    { name: "Gỏi cuốn (2 cuốn)", description: "Gỏi cuốn tôm thịt tươi, chấm tương đậu phộng", price: 15000, imageUrl: "https://images.unsplash.com/photo-1562967916-eb82221dfb44?w=400" },
    { name: "Cháo lòng", description: "Cháo lòng heo nóng hổi, hành phi, tiêu, quẩy", price: 25000, imageUrl: "https://images.unsplash.com/photo-1503764654157-72d979d9af2f?w=400" },
    // Tráng miệng / Đồ uống
    { name: "Chè đậu đỏ", description: "Chè đậu đỏ nước cốt dừa, thêm đá", price: 12000, imageUrl: "https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=400" },
    { name: "Chè ba màu", description: "Chè ba màu đậu xanh, đậu đỏ, rau câu, nước cốt dừa", price: 15000, imageUrl: "https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=400" },
    { name: "Sinh tố bơ", description: "Sinh tố bơ sáp béo ngậy, sữa đặc", price: 25000, imageUrl: "https://images.unsplash.com/photo-1553530666-ba11a7da3888?w=400" },
    { name: "Nước mía", description: "Nước mía tươi ép tại chỗ, thêm đá, tắc", price: 10000, imageUrl: "https://images.unsplash.com/photo-1553530666-ba11a7da3888?w=400" },
    { name: "Trà đào cam sả", description: "Trà đào cam sả thanh mát, đào ngâm tự nhiên", price: 18000, imageUrl: "https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400" },
    { name: "Trà sữa trân châu", description: "Trà sữa truyền thống, trân châu đường đen dẻo dai", price: 22000, imageUrl: "https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400" },
  ];
  const dishes: string[] = [];
  for (const d of dishesData) {
    const dish = await prisma.dish.create({ data: d });
    dishes.push(dish.id);
  }

  // ─── Menu Days (Mon 30 Mar – Sun 5 Apr 2026) ───
  console.log("📅 Menu days...");
  for (let i = 0; i < 7; i++) {
    // Start from Monday of this week (30 Mar 2026)
    const monday = new Date(2026, 2, 30); // months are 0-indexed
    const date = new Date(monday);
    date.setDate(monday.getDate() + i);
    date.setHours(0, 0, 0, 0);
    // pick 10-15 random dishes for each day
    const shuffled = [...dishes].sort(() => Math.random() - 0.5);
    const dayDishes = shuffled.slice(0, 10 + Math.floor(Math.random() * 6));
    await prisma.menuDay.create({
      data: {
        date,
        dishes: {
          create: dayDishes.map((dishId, idx) => ({
            dishId,
            isSoldOut: idx === dayDishes.length - 1 && Math.random() > 0.5, // random sold-out for last dish
          })),
        },
      },
    });
  }

  // ─── Banners ───
  console.log("🖼️  Banners...");
  await prisma.banner.createMany({
    data: [
      { title: "Khai trương UMT Shop", imageUrl: "https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?w=800", link: null, isActive: true },
      { title: "Đồng phục mới 2026", imageUrl: "https://images.unsplash.com/photo-1441984904996-e0b6ba687e04?w=800", link: null, isActive: true },
      { title: "Ưu đãi căn tin tuần này", imageUrl: "https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800", link: null, isActive: true },
      { title: "Flash Sale cuối tháng", imageUrl: "https://images.unsplash.com/photo-1607083206869-4c7672e72a8a?w=800", link: null, isActive: false },
    ],
  });

  // ─── Shop Orders (this week: 30 Mar – 5 Apr 2026) ───
  console.log("🛒 Shop orders...");
  const shopStatuses: ShopOrderStatus[] = [
    ShopOrderStatus.COMPLETED,
    ShopOrderStatus.COMPLETED,
    ShopOrderStatus.COMPLETED,
    ShopOrderStatus.READY,
    ShopOrderStatus.PREPARING,
    ShopOrderStatus.PLACED,
    ShopOrderStatus.CANCELLED,
  ];
  const payments: PaymentMethod[] = [PaymentMethod.BANKING, PaymentMethod.E_WALLET, PaymentMethod.CASH];

  // Fetch all variants for order creation
  const allVariants = await prisma.productVariant.findMany({
    where: { stockQuantity: { gt: 0 } },
    include: { product: true },
  });

  const weekMonday = new Date(2026, 2, 30);
  for (let i = 0; i < 25; i++) {
    const custId = customers[Math.floor(Math.random() * customers.length)];
    const status = shopStatuses[Math.floor(Math.random() * shopStatuses.length)];
    const payment = payments[Math.floor(Math.random() * payments.length)];
    const dayOffset = Math.floor(Math.random() * 7); // 0-6 within this week
    const createdAt = new Date(weekMonday);
    createdAt.setDate(weekMonday.getDate() + dayOffset);
    createdAt.setHours(8 + Math.floor(Math.random() * 10), Math.floor(Math.random() * 60), 0, 0);

    // pick 1-3 random variants
    const numItems = 1 + Math.floor(Math.random() * 3);
    const shuffledV = [...allVariants].sort(() => Math.random() - 0.5).slice(0, numItems);
    const orderItems = shuffledV.map((v) => {
      const qty = 1 + Math.floor(Math.random() * 3);
      return {
        variantId: v.id,
        quantity: qty,
        price: (v.product.basePrice + v.priceModifier) * qty,
      };
    });
    const totalAmount = orderItems.reduce((s, it) => s + it.price, 0);

    await prisma.shopOrder.create({
      data: {
        userId: custId,
        totalAmount,
        status,
        paymentMethod: payment,
        qrCode: qr(),
        createdAt,
        items: { create: orderItems },
      },
    });
  }

  // ─── Canteen Orders (this week: 30 Mar – 5 Apr 2026) ───
  console.log("🍴 Canteen orders...");
  const canteenStatuses: CanteenOrderStatus[] = [
    CanteenOrderStatus.COMPLETED,
    CanteenOrderStatus.COMPLETED,
    CanteenOrderStatus.COMPLETED,
    CanteenOrderStatus.READY,
    CanteenOrderStatus.PREPARING,
    CanteenOrderStatus.PLACED,
    CanteenOrderStatus.CANCELLED,
  ];

  const allDishes = await prisma.dish.findMany();
  for (let i = 0; i < 30; i++) {
    const custId = customers[Math.floor(Math.random() * customers.length)];
    const status = canteenStatuses[Math.floor(Math.random() * canteenStatuses.length)];
    const slotId = slots[Math.floor(Math.random() * slots.length)];
    const dayOffset = Math.floor(Math.random() * 7);
    const date = new Date(weekMonday);
    date.setDate(weekMonday.getDate() + dayOffset);
    date.setHours(0, 0, 0, 0);

    const numItems = 1 + Math.floor(Math.random() * 3);
    const shuffledD = [...allDishes].sort(() => Math.random() - 0.5).slice(0, numItems);
    const orderItems = shuffledD.map((d) => {
      const qty = 1 + Math.floor(Math.random() * 2);
      return { dishId: d.id, quantity: qty, price: d.price * qty };
    });
    const totalAmount = orderItems.reduce((s, it) => s + it.price, 0);

    await prisma.canteenOrder.create({
      data: {
        userId: custId,
        pickupSlotId: slotId,
        date,
        totalAmount,
        status,
        qrCode: qr(),
        createdAt: date,
        items: { create: orderItems },
      },
    });
  }

  // ─── Today's orders for live dashboard (1 Apr 2026) ───
  console.log("📊 Today's orders for dashboard...");
  const today = new Date(2026, 3, 1); // April 1, 2026
  today.setHours(0, 0, 0, 0);

  for (let i = 0; i < 5; i++) {
    const custId = customers[Math.floor(Math.random() * customers.length)];
    const shuffledV = [...allVariants].sort(() => Math.random() - 0.5).slice(0, 1 + Math.floor(Math.random() * 2));
    const items = shuffledV.map((v) => {
      const q = 1 + Math.floor(Math.random() * 2);
      return { variantId: v.id, quantity: q, price: (v.product.basePrice + v.priceModifier) * q };
    });
    await prisma.shopOrder.create({
      data: {
        userId: custId,
        totalAmount: items.reduce((s, it) => s + it.price, 0),
        status: [ShopOrderStatus.PLACED, ShopOrderStatus.PREPARING, ShopOrderStatus.READY][Math.floor(Math.random() * 3)],
        paymentMethod: payments[Math.floor(Math.random() * payments.length)],
        qrCode: qr(),
        createdAt: today,
        items: { create: items },
      },
    });
  }

  for (let i = 0; i < 5; i++) {
    const custId = customers[Math.floor(Math.random() * customers.length)];
    const slotId = slots[Math.floor(Math.random() * slots.length)];
    const shuffledD = [...allDishes].sort(() => Math.random() - 0.5).slice(0, 1 + Math.floor(Math.random() * 2));
    const items = shuffledD.map((d) => {
      const q = 1 + Math.floor(Math.random() * 2);
      return { dishId: d.id, quantity: q, price: d.price * q };
    });
    await prisma.canteenOrder.create({
      data: {
        userId: custId,
        pickupSlotId: slotId,
        date: today,
        totalAmount: items.reduce((s, it) => s + it.price, 0),
        status: [CanteenOrderStatus.PLACED, CanteenOrderStatus.PREPARING, CanteenOrderStatus.READY][Math.floor(Math.random() * 3)],
        qrCode: qr(),
        createdAt: today,
        items: { create: items },
      },
    });
  }

  console.log("✅ Seed completed successfully!");
  console.log("───────────────────────────────");
  console.log("👤 Admin: admin@umt.edu.vn / Admin@123");
  console.log("👤 Staff: staff@umt.edu.vn / Staff@123");
  console.log("👤 Customers (8): User@123");
  console.log("📦 28 products (7 categories incl. default)");
  console.log("🍜 25 dishes + 7 menu days (30/3–5/4/2026) + 6 pickup slots");
  console.log("🖼️  4 banners");
  console.log("🛒 30 shop orders + 35 canteen orders");
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
