import { useEffect, useState, useCallback } from 'react';
import { FiSearch, FiCheck } from 'react-icons/fi';
import api from '../services/api';
import toast from 'react-hot-toast';
import dayjs from 'dayjs';

const STATUSES = ['PLACED', 'PREPARING', 'READY', 'COMPLETED'];
const STATUS_LABELS = { PLACED: 'Mới', PREPARING: 'Đang chuẩn bị', READY: 'Sẵn sàng', COMPLETED: 'Hoàn thành', CANCELLED: 'Đã huỷ' };
const NEXT_STATUS = { PLACED: 'PREPARING', PREPARING: 'READY', READY: 'COMPLETED' };
const fmt = (v) => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(v);

export default function OrdersPage() {
  const [orders, setOrders] = useState([]);
  const [activeStatus, setActiveStatus] = useState('PLACED');
  const [date, setDate] = useState(dayjs().format('YYYY-MM-DD'));
  const [search, setSearch] = useState('');
  const [qrInput, setQrInput] = useState('');

  const load = useCallback(async () => {
    try {
      const res = await api.get(`/staff/orders?date=${date}`);
      setOrders(res.data || []);
    } catch { /* ignore */ }
  }, [date]);

  useEffect(() => { load(); }, [load]);

  const counts = STATUSES.reduce((acc, s) => {
    acc[s] = orders.filter((o) => o.status === s).length;
    return acc;
  }, {});

  const filtered = orders
    .filter((o) => o.status === activeStatus)
    .filter((o) => {
      if (!search) return true;
      const s = search.toLowerCase();
      return (o.id || '').toLowerCase().includes(s) || (o.qrCode || '').toLowerCase().includes(s);
    });

  const updateStatus = async (order) => {
    const next = NEXT_STATUS[order.status];
    if (!next) return;
    try {
      const type = order.shopOrderId ? 'shop' : 'canteen';
      await api.patch(`/staff/orders/${type}/${order.id}/status`, { status: next });
      toast.success(`Cập nhật → ${STATUS_LABELS[next]}`);
      load();
    } catch (err) { toast.error(String(err)); }
  };

  const handleScanQr = async () => {
    if (!qrInput.trim()) return;
    try {
      await api.post('/staff/orders/scan-qr', { qrCode: qrInput.trim() });
      toast.success('Quét QR thành công — Đã giao hàng');
      setQrInput('');
      load();
    } catch (err) { toast.error(String(err)); }
  };

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Xử lý đơn hàng</h1>
        <input type="date" value={date} onChange={(e) => setDate(e.target.value)} style={{ width: 'auto' }} />
      </div>

      {/* Status overview boxes - AD-06 */}
      <div className="stat-grid">
        {STATUSES.map((s) => (
          <div key={s} className={`stat-box ${activeStatus === s ? 'active' : 'default'}`} onClick={() => setActiveStatus(s)} style={{ cursor: 'pointer' }}>
            <div className="stat-value">{counts[s] || 0}</div>
            <div className="stat-label">{STATUS_LABELS[s]}</div>
          </div>
        ))}
      </div>

      {/* QR Scanner */}
      <div className="card-bordered" style={{ marginBottom: 20, display: 'flex', gap: 12, alignItems: 'center' }}>
        <span className="bold-italic" style={{ whiteSpace: 'nowrap' }}>Quét QR:</span>
        <input placeholder="Nhập mã QR..." value={qrInput} onChange={(e) => setQrInput(e.target.value)} onKeyDown={(e) => e.key === 'Enter' && handleScanQr()} />
        <button className="pill-btn pill-btn-primary" onClick={handleScanQr} style={{ whiteSpace: 'nowrap' }}>Xác nhận</button>
      </div>

      {/* Search + Order list */}
      <div className="search-row">
        <div className="search-input"><FiSearch size={18} /><input placeholder="Tìm ID đơn hàng..." value={search} onChange={(e) => setSearch(e.target.value)} /></div>
      </div>

      <table>
        <thead><tr><th>Loại</th><th>ID</th><th>SL</th><th>Tổng tiền</th><th>Thanh toán</th><th>Thời gian</th><th style={{ width: 120 }}>Thao tác</th></tr></thead>
        <tbody>
          {filtered.map((o) => {
            const type = o.shopOrderId ? 'Shop' : 'Căn tin';
            const items = o.items || [];
            return (
              <tr key={o.id}>
                <td><span style={{ background: type === 'Shop' ? '#E54D4D20' : '#0084FF20', color: type === 'Shop' ? '#E54D4D' : '#0084FF', padding: '2px 10px', borderRadius: 12, fontSize: 12, fontWeight: 700 }}>{type}</span></td>
                <td className="bold-italic" style={{ fontSize: 12 }}>{(o.id || '').slice(0, 8)}...</td>
                <td>{items.length} món</td>
                <td className="bold-italic">{fmt(o.totalAmount || 0)}</td>
                <td style={{ fontSize: 12 }}>{o.paymentMethod}</td>
                <td style={{ fontSize: 12 }}>{dayjs(o.createdAt).format('HH:mm')}</td>
                <td>
                  {NEXT_STATUS[o.status] && (
                    <button className="pill-btn pill-btn-primary" style={{ padding: '4px 14px', fontSize: 11 }} onClick={() => updateStatus(o)}>
                      <FiCheck size={14} /> {STATUS_LABELS[NEXT_STATUS[o.status]]}
                    </button>
                  )}
                </td>
              </tr>
            );
          })}
          {filtered.length === 0 && <tr><td colSpan={7} style={{ textAlign: 'center', color: '#8E8E93', padding: 24 }}>Không có đơn hàng</td></tr>}
        </tbody>
      </table>
    </div>
  );
}
