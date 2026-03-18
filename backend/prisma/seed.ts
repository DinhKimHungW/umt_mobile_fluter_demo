import { PrismaClient, Role } from "@prisma/client";
import bcrypt from "bcrypt";

const prisma = new PrismaClient();

async function main() {
  // Seed SystemConfig
  await prisma.systemConfig.upsert({
    where: { key: "CANTEEN_CUTOFF_TIME" },
    update: {},
    create: { key: "CANTEEN_CUTOFF_TIME", value: "09:00" },
  });

  // Seed Admin user
  const adminPassword = await bcrypt.hash("Admin@123", 10);
  const admin = await prisma.user.upsert({
    where: { email: "admin@umt.edu.vn" },
    update: {},
    create: {
      email: "admin@umt.edu.vn",
      passwordHash: adminPassword,
      role: Role.ADMIN,
      profile: { create: { fullName: "System Admin" } },
    },
  });

  // Seed Canteen Staff user
  const staffPassword = await bcrypt.hash("Staff@123", 10);
  await prisma.user.upsert({
    where: { email: "staff@umt.edu.vn" },
    update: {},
    create: {
      email: "staff@umt.edu.vn",
      passwordHash: staffPassword,
      role: Role.CANTEEN_STAFF,
      profile: { create: { fullName: "Canteen Staff" } },
    },
  });

  // Seed Pickup Slots
  const slots = [
    { startTime: "11:00", endTime: "11:30", maxCapacity: 30 },
    { startTime: "11:30", endTime: "12:00", maxCapacity: 30 },
    { startTime: "12:00", endTime: "12:30", maxCapacity: 30 },
    { startTime: "12:30", endTime: "13:00", maxCapacity: 20 },
  ];
  for (const slot of slots) {
    await prisma.pickupSlot.create({ data: slot });
  }

  // Seed Categories
  const cat1 = await prisma.category.create({
    data: { name: "Đồng phục", description: "Đồng phục chính thức UMT" },
  });
  const cat2 = await prisma.category.create({
    data: { name: "Quà lưu niệm", description: "Quà lưu niệm thương hiệu UMT" },
  });

  console.log("✅ Seed completed successfully!");
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
