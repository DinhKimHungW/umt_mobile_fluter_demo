import { useEffect, useState } from 'react';
import { FiShoppingBag, FiCoffee, FiUsers, FiDollarSign, FiTrendingUp, FiPackage, FiClock } from 'react-icons/fi';
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Legend, PieChart, Pie, Cell } from 'recharts';
import dayjs from 'dayjs';
import api from '../services/api';

const vnd = (v) => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(v || 0);
const STATUS_COLORS = { PENDING: '#F5A623', CONFIRMED: '#0084FF', PROCESSING: '#0084FF', READY: '#34A853', PICKED_UP: '#34A853', DELIVERED: '#34A853', CANCELLED: '#E54D4D' };
const STATUS_LABELS = { PENDING: 'Chờ xác nhận', CONFIRMED: 'Đã xác nhận', PROCESSING: 'Đang xử lý', READY: 'Sẵn sàng', PICKED_UP: 'Đã lấy', DELIVERED: 'Đã giao', CANCELLED: 'Đã hủy' };

export default function DashboardPage() {
  const [stats, setStats] = useState({ shopOrders: 0, canteenOrders: 0, users: 0, revenue: 0, shopRevenue: 0, canteenRevenue: 0 });
  const [chartData, setChartData] = useState([]);
  const [recentOrders, setRecentOrders] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    (async () => {
      try {
        const today = dayjs().format('YYYY-MM-DD');
        const [ordersRes, usersRes, revenueRes] = await Promise.all([
          api.get('/staff/orders?date=' + today).catch(() => ({ data: [] })),
          api.get('/admin/users?page=1&limit=1').catch(() => ({ data: { total: 0 } })),
          api.get('/admin/reports/revenue?type=all').catch(() => ({ data: {} })),
        ]);
        const orders = Array.isArray(ordersRes.data) ? ordersRes.data : [];
        const summary = revenueRes.data?.summary || {};
        const byDate = (revenueRes.data?.byDate || []).slice(-14).map((d) => ({
          date: dayjs(d.date).format('DD/MM'),
          Shop: d.shop || 0,
          'Căn tin': d.canteen || 0,
        }));

        setStats({
          shopOrders: orders.filter((o) => o.shopOrderId).length,
          canteenOrders: orders.filter((o) => o.canteenOrderId).length,
          users: usersRes.data?.pagination?.total || 0,
          revenue: summary.totalRevenue || 0,
          shopRevenue: summary.shopRevenue || 0,
          canteenRevenue: summary.canteenRevenue || 0,
        });
        setChartData(byDate);
        setRecentOrders(orders.slice(-10).reverse());
      } catch { /* ignore */ }
      setLoading(false);
    })();
  }, []);

  const statCards = [
    { icon: FiShoppingBag, label: 'Đơn Shop hôm nay', value: stats.shopOrders, color: '#0084FF', bg: '#EBF5FF' },
    { icon: FiCoffee, label: 'Đơn Căn tin hôm nay', value: stats.canteenOrders, color: '#34A853', bg: '#E8F5E9' },
    { icon: FiUsers, label: 'Người dùng', value: stats.users, color: '#1B2A4E', bg: '#E8EAF0' },
    { icon: FiDollarSign, label: 'Tổng doanh thu', value: vnd(stats.revenue), color: '#E54D4D', bg: '#FDE8E8' },
  ];

  const pieData = [
    { name: 'Shop', value: stats.shopRevenue },
    { name: 'Căn tin', value: stats.canteenRevenue },
  ];
  const PIE_COLORS = ['#0084FF', '#34A853'];

  if (loading) return <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', height: '60vh' }}><div className="stat-value" style={{ color: '#8E8E93' }}>Đang tải...</div></div>;

  return (
    <div className="dash">
      {/* Header */}
      <div className="dash-header">
        <div>
          <h1 className="page-title">Dashboard</h1>
          <p style={{ color: '#8E8E93', marginTop: 4, fontSize: 14 }}>
            <FiClock size={14} style={{ marginRight: 4, verticalAlign: 'middle' }} />
            {dayjs().format('dddd, DD/MM/YYYY')}
          </p>
        </div>
        <div className="dash-header-badge">
          <FiTrendingUp size={18} />
          <span>Tổng quan hệ thống</span>
        </div>
      </div>

      {/* Stat Cards */}
      <div className="dash-stats">
        {statCards.map((c, i) => (
          <div key={i} className="dash-stat-card" style={{ borderLeftColor: c.color }}>
            <div className="dash-stat-icon" style={{ background: c.bg }}>
              <c.icon size={22} color={c.color} />
            </div>
            <div className="dash-stat-info">
              <div className="dash-stat-label">{c.label}</div>
              <div className="dash-stat-value" style={{ color: c.color }}>{c.value}</div>
            </div>
          </div>
        ))}
      </div>

      {/* Charts Row */}
      <div className="dash-charts-row">
        {/* Revenue Chart */}
        <div className="dash-card dash-chart-main">
          <div className="dash-card-header">
            <h3><FiTrendingUp size={16} style={{ marginRight: 8, verticalAlign: 'middle' }} />Doanh thu 14 ngày gần nhất</h3>
          </div>
          <div style={{ width: '100%', height: 300 }}>
            {chartData.length > 0 ? (
              <ResponsiveContainer>
                <BarChart data={chartData} margin={{ top: 8, right: 16, left: 0, bottom: 0 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#eee" />
                  <XAxis dataKey="date" tick={{ fontSize: 12 }} />
                  <YAxis tick={{ fontSize: 12 }} tickFormatter={(v) => v >= 1000000 ? `${(v / 1000000).toFixed(1)}M` : v >= 1000 ? `${(v / 1000).toFixed(0)}K` : v} />
                  <Tooltip formatter={(v) => vnd(v)} labelStyle={{ fontWeight: 700 }} />
                  <Legend />
                  <Bar dataKey="Shop" fill="#0084FF" radius={[4, 4, 0, 0]} />
                  <Bar dataKey="Căn tin" fill="#34A853" radius={[4, 4, 0, 0]} />
                </BarChart>
              </ResponsiveContainer>
            ) : (
              <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', height: '100%', color: '#8E8E93' }}>Chưa có dữ liệu doanh thu</div>
            )}
          </div>
        </div>

        {/* Revenue Pie */}
        <div className="dash-card dash-chart-side">
          <div className="dash-card-header">
            <h3><FiPackage size={16} style={{ marginRight: 8, verticalAlign: 'middle' }} />Tỷ lệ doanh thu</h3>
          </div>
          <div style={{ width: '100%', height: 220 }}>
            {stats.revenue > 0 ? (
              <ResponsiveContainer>
                <PieChart>
                  <Pie data={pieData} cx="50%" cy="50%" innerRadius={50} outerRadius={80} paddingAngle={4} dataKey="value" label={({ name, percent }) => `${name}: ${(percent * 100).toFixed(0)}%`}>
                    {pieData.map((_, i) => <Cell key={i} fill={PIE_COLORS[i]} />)}
                  </Pie>
                  <Tooltip formatter={(v) => vnd(v)} />
                </PieChart>
              </ResponsiveContainer>
            ) : (
              <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', height: '100%', color: '#8E8E93' }}>Chưa có doanh thu</div>
            )}
          </div>
          <div className="dash-pie-legend">
            <div><span className="dash-dot" style={{ background: '#0084FF' }} /> Shop: {vnd(stats.shopRevenue)}</div>
            <div><span className="dash-dot" style={{ background: '#34A853' }} /> Căn tin: {vnd(stats.canteenRevenue)}</div>
          </div>
        </div>
      </div>

      {/* Recent Orders */}
      <div className="dash-card" style={{ marginTop: 20 }}>
        <div className="dash-card-header">
          <h3><FiClock size={16} style={{ marginRight: 8, verticalAlign: 'middle' }} />Đơn hàng hôm nay</h3>
          <span style={{ color: '#8E8E93', fontSize: 13 }}>{recentOrders.length} đơn gần nhất</span>
        </div>
        {recentOrders.length > 0 ? (
          <div style={{ overflowX: 'auto' }}>
            <table>
              <thead>
                <tr>
                  <th>Mã đơn</th>
                  <th>Loại</th>
                  <th>Khách hàng</th>
                  <th>Tổng tiền</th>
                  <th>Trạng thái</th>
                  <th>Thời gian</th>
                </tr>
              </thead>
              <tbody>
                {recentOrders.map((o) => (
                  <tr key={o.id}>
                    <td style={{ fontWeight: 700, fontStyle: 'italic', fontSize: 12 }}>{o.id.slice(0, 8)}...</td>
                    <td>
                      <span className="dash-type-badge" style={{ background: o.type === 'shop' ? '#EBF5FF' : '#E8F5E9', color: o.type === 'shop' ? '#0084FF' : '#34A853' }}>
                        {o.type === 'shop' ? 'Shop' : 'Căn tin'}
                      </span>
                    </td>
                    <td>{o.user?.profile?.fullName || o.user?.email || '—'}</td>
                    <td style={{ fontWeight: 700 }}>{vnd(o.totalAmount)}</td>
                    <td>
                      <span className="dash-status-badge" style={{ background: STATUS_COLORS[o.status] || '#8E8E93' }}>
                        {STATUS_LABELS[o.status] || o.status}
                      </span>
                    </td>
                    <td style={{ color: '#8E8E93', fontSize: 12 }}>{dayjs(o.createdAt).format('HH:mm')}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : (
          <div style={{ textAlign: 'center', padding: '32px 0', color: '#8E8E93' }}>Chưa có đơn hàng hôm nay</div>
        )}
      </div>
    </div>
  );
}
