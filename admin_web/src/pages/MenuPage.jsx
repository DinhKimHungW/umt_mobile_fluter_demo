import { useEffect, useState, useCallback } from 'react';
import { FiPlus, FiTrash2 } from 'react-icons/fi';
import api from '../services/api';
import toast from 'react-hot-toast';
import dayjs from 'dayjs';

export default function MenuPage() {
  const [menuDays, setMenuDays] = useState([]);
  const [dishes, setDishes] = useState([]);
  const [modal, setModal] = useState(false);
  const [form, setForm] = useState({ date: dayjs().format('YYYY-MM-DD'), dishIds: [] });

  const load = useCallback(async () => {
    try {
      const from = dayjs().startOf('week').format('YYYY-MM-DD');
      const to = dayjs().endOf('week').add(7, 'day').format('YYYY-MM-DD');
      const [menuRes, dishRes] = await Promise.all([
        api.get(`/canteen/menu?startDate=${from}&endDate=${to}`),
        api.get('/admin/dishes'),
      ]);
      setMenuDays(menuRes.data || []);
      setDishes(dishRes.data || []);
    } catch { /* ignore */ }
  }, []);

  useEffect(() => { load(); }, [load]);

  const handleCreate = async () => {
    if (form.dishIds.length === 0) { toast.error('Chọn ít nhất 1 món'); return; }
    try {
      await api.post('/admin/menu', form);
      toast.success('Tạo thực đơn thành công');
      setModal(false);
      load();
    } catch (err) { toast.error(String(err)); }
  };

  const handleDelete = async (id) => {
    if (!window.confirm('Xoá thực đơn ngày này?')) return;
    try { await api.delete(`/admin/menu/${id}`); toast.success('Đã xoá'); load(); } catch (err) { toast.error(String(err)); }
  };

  const toggleDish = (id) => {
    setForm((f) => ({
      ...f,
      dishIds: f.dishIds.includes(id) ? f.dishIds.filter((d) => d !== id) : [...f.dishIds, id],
    }));
  };

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Thực đơn căn tin</h1>
        <button className="pill-btn pill-btn-primary" onClick={() => { setForm({ date: dayjs().format('YYYY-MM-DD'), dishIds: [] }); setModal(true); }}><FiPlus /> Tạo thực đơn</button>
      </div>

      {menuDays.length === 0 ? (
        <p style={{ color: '#8E8E93', textAlign: 'center', padding: 40 }}>Chưa có thực đơn trong tuần này</p>
      ) : (
        menuDays.map((md) => (
          <div key={md.id} className="card-bordered" style={{ marginBottom: 16 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12 }}>
              <span className="bold-italic" style={{ fontSize: 16 }}>{dayjs(md.date).format('dddd, DD/MM/YYYY')}</span>
              <button onClick={() => handleDelete(md.id)} style={{ border: 'none', background: 'none', cursor: 'pointer' }}><FiTrash2 color="#E54D4D" size={18} /></button>
            </div>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
              {(md.dishes || []).map((d) => (
                <span key={d.id} style={{ background: '#F4F6F9', padding: '6px 14px', borderRadius: 20, fontSize: 13, fontWeight: 600 }}>
                  <span className={`status-dot ${d.dish?.isSoldOut ? 'inactive' : 'active'}`} />
                  {d.dish?.name}
                </span>
              ))}
            </div>
          </div>
        ))
      )}

      {modal && (
        <div className="modal-overlay" onClick={() => setModal(false)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()}>
            <h2 className="modal-title">Tạo thực đơn mới</h2>
            <div className="form-group"><label>Ngày</label><input type="date" value={form.date} onChange={(e) => setForm({ ...form, date: e.target.value })} /></div>
            <div className="form-group">
              <label>Chọn món</label>
              <div style={{ maxHeight: 300, overflowY: 'auto', border: '1px solid #eee', borderRadius: 8, padding: 8 }}>
                {dishes.map((d) => (
                  <label key={d.id} style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '8px 4px', cursor: 'pointer' }}>
                    <input type="checkbox" checked={form.dishIds.includes(d.id)} onChange={() => toggleDish(d.id)} />
                    <span className={`status-dot ${d.isSoldOut ? 'inactive' : 'active'}`} />
                    <span className="bold-italic">{d.name}</span>
                    <span style={{ marginLeft: 'auto', color: '#8E8E93', fontSize: 12 }}>{new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(d.price)}</span>
                  </label>
                ))}
              </div>
            </div>
            <div style={{ display: 'flex', gap: 12, marginTop: 20 }}>
              <button className="pill-btn pill-btn-outline" onClick={() => setModal(false)}>Huỷ</button>
              <button className="pill-btn pill-btn-primary" onClick={handleCreate}>Tạo thực đơn</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
