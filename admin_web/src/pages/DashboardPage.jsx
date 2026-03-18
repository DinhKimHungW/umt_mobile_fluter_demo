import { useEffect, useState } from 'react';
import { FiShoppingBag, FiCoffee, FiUsers, FiDollarSign } from 'react-icons/fi';
import api from '../services/api';

export default function DashboardPage() {
  const [stats, setStats] = useState({ shopOrders: 0, canteenOrders: 0, users: 0, revenue: 0 });

  useEffect(() => {
    (async () => {
      try {
        const [ordersRes, usersRes, revenueRes] = await Promise.all([
          api.get('/staff/orders?date=' + new Date().toISOString().slice(0, 10)).catch(() => ({ data: [] })),
          api.get('/admin/users?page=1&limit=1').catch(() => ({ data: { total: 0 } })),
          api.get('/admin/reports/revenue?type=all').catch(() => ({ data: [] })),
        ]);
        const orders = ordersRes.data || [];
        setStats({
          shopOrders: Array.isArray(orders) ? orders.filter((o) => o.shopOrderId).length : 0,
          canteenOrders: Array.isArray(orders) ? orders.filter((o) => o.canteenOrderId).length : 0,
          users: usersRes.data?.pagination?.total || 0,
          revenue: revenueRes.data?.summary?.totalRevenue || 0,
        });
      } catch { /* ignore */ }
    })();
  }, []);

  const cards = [
    { icon: FiShoppingBag, label: 'Đơn Shop hôm nay', value: stats.shopOrders, color: '#0084FF' },
    { icon: FiCoffee, label: 'Đơn Căn tin hôm nay', value: stats.canteenOrders, color: '#34A853' },
    { icon: FiUsers, label: 'Người dùng', value: stats.users, color: '#1B2A4E' },
    { icon: FiDollarSign, label: 'Tổng doanh thu', value: new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(stats.revenue), color: '#E54D4D' },
  ];

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Dashboard</h1>
      </div>
      <div className="stat-grid">
        {cards.map((c, i) => (
          <div key={i} className="card-bordered" style={{ textAlign: 'center', borderColor: c.color }}>
            <c.icon size={32} color={c.color} />
            <div className="stat-value" style={{ color: c.color, marginTop: 8 }}>{c.value}</div>
            <div className="stat-label" style={{ color: '#8E8E93' }}>{c.label}</div>
          </div>
        ))}
      </div>
    </div>
  );
}
