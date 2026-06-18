import { useEffect, useState, useCallback } from 'react';
import { FiSearch, FiCheck, FiEye, FiX } from 'react-icons/fi';
import api from '../services/api';
import toast from 'react-hot-toast';
import dayjs from 'dayjs';

const STATUSES = ['PLACED', 'PREPARING', 'READY', 'COMPLETED'];
const STATUS_LABELS = { PLACED: 'Mới', PREPARING: 'Đang chuẩn bị', READY: 'Sẵn sàng', COMPLETED: 'Hoàn thành', CANCELLED: 'Đã huỷ' };
const NEXT_STATUS = { PLACED: 'PREPARING', PREPARING: 'READY', READY: 'COMPLETED' };
const STATUS_COLOR = { PLACED: '#F5A623', PREPARING: '#0084FF', READY: '#34A853', COMPLETED: '#8E8E93', CANCELLED: '#E54D4D' };
const fmt = (v) => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(v);

export default function OrdersPage() {
  const [orders, setOrders] = useState([]);
  const [activeStatus, setActiveStatus] = useState('PLACED');
  const [date, setDate] = useState(dayjs().format('YYYY-MM-DD'));
  const [search, setSearch] = useState('');
  const [qrInput, setQrInput] = useState('');
  const [detail, setDetail] = useState(null);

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
      return (o.id || '').toLowerCase().includes(s) || (o.qrCode || '').toLowerCase().includes(s)
        || (o.user?.profile?.fullName || '').toLowerCase().includes(s)
        || (o.user?.email || '').toLowerCase().includes(s);
    });

  const updateStatus = async (order) => {
    const next = NEXT_STATUS[order.status];
    if (!next) return;
    try {
      const type = order.shopOrderId ? 'shop' : 'canteen';
      await api.patch(`/staff/orders/${type}/${order.id}/status`, { status: next });
      toast.success(`Cập nhật → ${STATUS_LABELS[next]}`);
      load();
      if (detail?.id === order.id) setDetail((d) => d ? { ...d, status: next } : d);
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

  const viewDetail = (order) => setDetail(order);

  const getItemName = (item, isShop) => {
    if (isShop) {
      const p = item.variant?.product;
      const v = item.variant;
      let name = p?.name || 'Sản phẩm';
      if (v?.size || v?.color) name += ` (${[v.size, v.color].filter(Boolean).join(', ')})`;
      return name;
    }
    return item.dish?.name || 'Món ăn';
  };

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Xử lý đơn hàng</h1>
        <input type="date" value={date} onChange={(e) => setDate(e.target.value)} style={{ width: 'auto' }} />
      </div>

      {/* Status overview boxes */}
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
        <div className="search-input"><FiSearch size={18} /><input placeholder="Tìm ID, QR, tên, email..." value={search} onChange={(e) => setSearch(e.target.value)} /></div>
      </div>

      <table>
        <thead><tr><th>Loại</th><th>ID</th><th>Khách hàng</th><th>SL</th><th>Tổng tiền</th><th>Thời gian</th><th style={{ width: 220 }}>Thao tác</th></tr></thead>
        <tbody>
          {filtered.map((o) => {
            const type = o.shopOrderId ? 'Shop' : 'Căn tin';
            const items = o.items || [];
            return (
              <tr key={o.id}>
                <td><span style={{ background: type === 'Shop' ? '#E54D4D20' : '#0084FF20', color: type === 'Shop' ? '#E54D4D' : '#0084FF', padding: '2px 10px', borderRadius: 12, fontSize: 12, fontWeight: 700 }}>{type}</span></td>
                <td className="bold-italic" style={{ fontSize: 12 }}>{(o.id || '').slice(0, 8)}...</td>
                <td style={{ fontSize: 12 }}>{o.user?.profile?.fullName || o.user?.email || '—'}</td>
                <td>{items.length} món</td>
                <td className="bold-italic">{fmt(o.totalAmount || 0)}</td>
                <td style={{ fontSize: 12 }}>{dayjs(o.createdAt).format('HH:mm')}</td>
                <td style={{ display: 'flex', gap: 6, flexWrap: 'nowrap' }}>
                  <button className="pill-btn pill-btn-outline" style={{ padding: '4px 10px', fontSize: 11, whiteSpace: 'nowrap' }} onClick={() => viewDetail(o)}>
                    <FiEye size={13} /> Chi tiết
                  </button>
                  {NEXT_STATUS[o.status] && (
                    <button className="pill-btn pill-btn-primary" style={{ padding: '4px 10px', fontSize: 11, whiteSpace: 'nowrap' }} onClick={() => updateStatus(o)}>
                      <FiCheck size={13} /> {STATUS_LABELS[NEXT_STATUS[o.status]]}
                    </button>
                  )}
                </td>
              </tr>
            );
          })}
          {filtered.length === 0 && <tr><td colSpan={7} style={{ textAlign: 'center', color: '#8E8E93', padding: 24 }}>Không có đơn hàng</td></tr>}
        </tbody>
      </table>

      {/* Order Detail Modal */}
      {detail && (
        <div style={{ position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.5)', zIndex: 1000, display: 'flex', justifyContent: 'center', alignItems: 'center' }} onClick={() => setDetail(null)}>
          <div style={{ background: '#fff', borderRadius: 12, width: '90%', maxWidth: 560, maxHeight: '85vh', overflow: 'auto', padding: 28 }} onClick={(e) => e.stopPropagation()}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 20 }}>
              <h2 style={{ margin: 0, color: '#1B2A4E', fontWeight: 700, fontStyle: 'italic', fontSize: 20 }}>Chi tiết đơn hàng</h2>
              <button onClick={() => setDetail(null)} style={{ background: 'none', border: 'none', cursor: 'pointer', padding: 4 }}><FiX size={22} /></button>
            </div>

            {/* Order info */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px 20px', marginBottom: 20 }}>
              <div><span style={{ fontSize: 12, color: '#8E8E93' }}>Mã đơn</span><div style={{ fontWeight: 700, fontStyle: 'italic', fontSize: 13 }}>{detail.id}</div></div>
              <div><span style={{ fontSize: 12, color: '#8E8E93' }}>Loại</span><div><span style={{ background: detail.shopOrderId ? '#E54D4D20' : '#0084FF20', color: detail.shopOrderId ? '#E54D4D' : '#0084FF', padding: '2px 10px', borderRadius: 12, fontSize: 12, fontWeight: 700 }}>{detail.shopOrderId ? 'Shop' : 'Căn tin'}</span></div></div>
              <div><span style={{ fontSize: 12, color: '#8E8E93' }}>Khách hàng</span><div style={{ fontWeight: 600, fontSize: 13 }}>{detail.user?.profile?.fullName || '—'}</div></div>
              <div><span style={{ fontSize: 12, color: '#8E8E93' }}>Email</span><div style={{ fontSize: 13 }}>{detail.user?.email || '—'}</div></div>
              <div><span style={{ fontSize: 12, color: '#8E8E93' }}>Trạng thái</span><div><span style={{ background: STATUS_COLOR[detail.status] || '#8E8E93', color: '#fff', padding: '2px 10px', borderRadius: 12, fontSize: 12, fontWeight: 700 }}>{STATUS_LABELS[detail.status] || detail.status}</span></div></div>
              <div><span style={{ fontSize: 12, color: '#8E8E93' }}>Thời gian</span><div style={{ fontSize: 13 }}>{dayjs(detail.createdAt).format('DD/MM/YYYY HH:mm:ss')}</div></div>
              {detail.paymentMethod && <div><span style={{ fontSize: 12, color: '#8E8E93' }}>Thanh toán</span><div style={{ fontSize: 13 }}>{detail.paymentMethod}</div></div>}
              {detail.qrCode && <div><span style={{ fontSize: 12, color: '#8E8E93' }}>Mã QR</span><div style={{ fontSize: 12, fontFamily: 'monospace' }}>{detail.qrCode}</div></div>}
              {detail.pickupSlot && <div><span style={{ fontSize: 12, color: '#8E8E93' }}>Khung giờ nhận</span><div style={{ fontSize: 13 }}>{detail.pickupSlot.startTime} - {detail.pickupSlot.endTime}</div></div>}
            </div>

            {/* Items table */}
            <h3 style={{ margin: '0 0 10px', color: '#1B2A4E', fontWeight: 700, fontStyle: 'italic', fontSize: 15 }}>Danh sách sản phẩm</h3>
            <table style={{ fontSize: 13 }}>
              <thead><tr><th style={{ textAlign: 'left' }}>Sản phẩm</th><th style={{ width: 60, textAlign: 'center' }}>SL</th><th style={{ width: 110, textAlign: 'right' }}>Đơn giá</th><th style={{ width: 110, textAlign: 'right' }}>Thành tiền</th></tr></thead>
              <tbody>
                {(detail.items || []).map((item, i) => {
                  const isShop = !!detail.shopOrderId;
                  const name = getItemName(item, isShop);
                  const lineTotal = item.price * item.quantity;
                  return (
                    <tr key={i}>
                      <td style={{ fontWeight: 600 }}>{name}</td>
                      <td style={{ textAlign: 'center' }}>{item.quantity}</td>
                      <td style={{ textAlign: 'right' }}>{fmt(item.price)}</td>
                      <td style={{ textAlign: 'right', fontWeight: 700 }}>{fmt(lineTotal)}</td>
                    </tr>
                  );
                })}
              </tbody>
              <tfoot>
                <tr>
                  <td colSpan={3} style={{ textAlign: 'right', fontWeight: 700, fontStyle: 'italic', paddingTop: 8 }}>Tổng cộng:</td>
                  <td style={{ textAlign: 'right', fontWeight: 700, fontStyle: 'italic', fontSize: 15, color: '#E54D4D', paddingTop: 8 }}>{fmt(detail.totalAmount || 0)}</td>
                </tr>
              </tfoot>
            </table>

            {/* Action button */}
            {NEXT_STATUS[detail.status] && (
              <div style={{ marginTop: 16, display: 'flex', justifyContent: 'flex-end' }}>
                <button className="pill-btn pill-btn-primary" onClick={() => { updateStatus(detail); }}>
                  <FiCheck size={14} /> Chuyển sang: {STATUS_LABELS[NEXT_STATUS[detail.status]]}
                </button>
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
