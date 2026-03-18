import { useEffect, useState } from 'react';
import { FiDownload } from 'react-icons/fi';
import api from '../services/api';
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Legend } from 'recharts';
import dayjs from 'dayjs';

const fmt = (v) => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(v);

export default function ReportsPage() {
  const [summary, setSummary] = useState(null);
  const [chartData, setChartData] = useState([]);
  const [type, setType] = useState('all');
  const [loading, setLoading] = useState(false);
  const [startDate, setStartDate] = useState(dayjs().subtract(30, 'day').format('YYYY-MM-DD'));
  const [endDate, setEndDate] = useState(dayjs().format('YYYY-MM-DD'));

  const loadData = async () => {
    setLoading(true);
    try {
      const params = new URLSearchParams({ type });
      if (startDate) params.append('startDate', startDate);
      if (endDate) params.append('endDate', endDate);
      const res = await api.get(`/admin/reports/revenue?${params}`);
      const d = res.data || {};
      setSummary(d.summary || {});
      setChartData(
        (d.byDate || []).map((r) => ({
          ...r,
          dateLabel: dayjs(r.date).format('DD/MM'),
        }))
      );
    } catch { /* ignore */ }
    setLoading(false);
  };

  useEffect(() => { loadData(); }, [type, startDate, endDate]);

  const exportCSV = () => {
    if (!chartData.length) return;
    const headers = ['Ngày', 'Shop (VNĐ)', 'Căn tin (VNĐ)', 'Tổng (VNĐ)'];
    const rows = chartData.map((r) => [r.date, r.shop || 0, r.canteen || 0, r.total || 0]);
    // Add summary row
    if (summary) {
      rows.push([]);
      rows.push(['Tổng kết', summary.shopRevenue || 0, summary.canteenRevenue || 0, summary.totalRevenue || 0]);
      rows.push(['Số đơn Shop', summary.shopOrderCount || 0, '', '']);
      rows.push(['Số đơn Căn tin', summary.canteenOrderCount || 0, '', '']);
    }
    const bom = '\uFEFF';
    const csv = bom + [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `bao-cao-doanh-thu-${startDate}-${endDate}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Báo cáo doanh thu</h1>
        <div style={{ display: 'flex', gap: 8, alignItems: 'center', flexWrap: 'wrap' }}>
          {[
            { key: 'all', label: 'Tất cả' },
            { key: 'shop', label: 'Shop' },
            { key: 'canteen', label: 'Căn tin' },
          ].map((t) => (
            <button key={t.key} className={`pill-btn ${type === t.key ? 'pill-btn-primary' : 'pill-btn-outline'}`} onClick={() => setType(t.key)}>
              {t.label}
            </button>
          ))}
          <button className="pill-btn pill-btn-secondary" onClick={exportCSV} disabled={!chartData.length}>
            <FiDownload /> Xuất CSV
          </button>
        </div>
      </div>

      {/* Date range filter */}
      <div style={{ display: 'flex', gap: 12, marginBottom: 20, alignItems: 'center', flexWrap: 'wrap' }}>
        <div className="form-group" style={{ margin: 0 }}>
          <label style={{ fontSize: 12, marginBottom: 2 }}>Từ ngày</label>
          <input type="date" value={startDate} onChange={(e) => setStartDate(e.target.value)} />
        </div>
        <div className="form-group" style={{ margin: 0 }}>
          <label style={{ fontSize: 12, marginBottom: 2 }}>Đến ngày</label>
          <input type="date" value={endDate} onChange={(e) => setEndDate(e.target.value)} />
        </div>
      </div>

      {/* Summary cards */}
      {summary && (
        <div className="stat-grid" style={{ marginBottom: 24 }}>
          <div className="card-bordered" style={{ textAlign: 'center', borderColor: '#E54D4D' }}>
            <div style={{ color: '#8E8E93', fontSize: 13 }}>Tổng doanh thu</div>
            <div className="stat-value" style={{ color: '#E54D4D' }}>{fmt(summary.totalRevenue || 0)}</div>
          </div>
          <div className="card-bordered" style={{ textAlign: 'center', borderColor: '#0084FF' }}>
            <div style={{ color: '#8E8E93', fontSize: 13 }}>Doanh thu Shop</div>
            <div className="stat-value" style={{ color: '#0084FF' }}>{fmt(summary.shopRevenue || 0)}</div>
            <div style={{ color: '#8E8E93', fontSize: 11, marginTop: 4 }}>{summary.shopOrderCount || 0} đơn hàng</div>
          </div>
          <div className="card-bordered" style={{ textAlign: 'center', borderColor: '#34A853' }}>
            <div style={{ color: '#8E8E93', fontSize: 13 }}>Doanh thu Căn tin</div>
            <div className="stat-value" style={{ color: '#34A853' }}>{fmt(summary.canteenRevenue || 0)}</div>
            <div style={{ color: '#8E8E93', fontSize: 11, marginTop: 4 }}>{summary.canteenOrderCount || 0} đơn hàng</div>
          </div>
          <div className="card-bordered" style={{ textAlign: 'center', borderColor: '#1B2A4E' }}>
            <div style={{ color: '#8E8E93', fontSize: 13 }}>Tổng đơn hàng</div>
            <div className="stat-value" style={{ color: '#1B2A4E' }}>{(summary.shopOrderCount || 0) + (summary.canteenOrderCount || 0)}</div>
          </div>
        </div>
      )}

      {/* Chart */}
      <div className="card-bordered" style={{ padding: 24 }}>
        <h3 style={{ marginBottom: 16, color: '#1B2A4E', fontWeight: 700, fontStyle: 'italic' }}>Biểu đồ doanh thu theo ngày</h3>
        {loading ? (
          <p style={{ textAlign: 'center', color: '#8E8E93' }}>Đang tải...</p>
        ) : chartData.length === 0 ? (
          <p style={{ textAlign: 'center', color: '#8E8E93' }}>Không có dữ liệu trong khoảng thời gian này</p>
        ) : (
          <ResponsiveContainer width="100%" height={400}>
            <BarChart data={chartData}>
              <CartesianGrid strokeDasharray="3 3" />
              <XAxis dataKey="dateLabel" />
              <YAxis tickFormatter={(v) => `${(v / 1000).toFixed(0)}k`} />
              <Tooltip formatter={(v) => fmt(v)} />
              <Legend />
              {type !== 'canteen' && <Bar dataKey="shop" name="Shop" fill="#0084FF" radius={[4, 4, 0, 0]} />}
              {type !== 'shop' && <Bar dataKey="canteen" name="Căn tin" fill="#34A853" radius={[4, 4, 0, 0]} />}
              <Bar dataKey="total" name="Tổng" fill="#1B2A4E" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        )}
      </div>

      {/* Detail table */}
      {chartData.length > 0 && (
        <div className="card-bordered" style={{ padding: 24, marginTop: 20 }}>
          <h3 style={{ marginBottom: 16, color: '#1B2A4E', fontWeight: 700, fontStyle: 'italic' }}>Chi tiết theo ngày</h3>
          <table>
            <thead>
              <tr>
                <th>Ngày</th>
                <th>Shop</th>
                <th>Căn tin</th>
                <th>Tổng</th>
              </tr>
            </thead>
            <tbody>
              {chartData.map((r, i) => (
                <tr key={i}>
                  <td>{dayjs(r.date).format('DD/MM/YYYY')}</td>
                  <td>{fmt(r.shop || 0)}</td>
                  <td>{fmt(r.canteen || 0)}</td>
                  <td className="bold-italic">{fmt(r.total || 0)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
