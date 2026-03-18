import { useEffect, useState, useCallback } from 'react';
import { FiPlus, FiEdit2, FiTrash2, FiSearch } from 'react-icons/fi';
import api from '../services/api';
import toast from 'react-hot-toast';

const fmt = (v) => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(v);

export default function DishesPage() {
  const [items, setItems] = useState([]);
  const [search, setSearch] = useState('');
  const [modal, setModal] = useState(null);
  const [form, setForm] = useState({ name: '', description: '', price: '', imageUrl: '' });

  const load = useCallback(async () => {
    try {
      const res = await api.get('/admin/dishes');
      setItems(res.data || []);
    } catch { /* ignore */ }
  }, []);

  useEffect(() => { load(); }, [load]);

  const openCreate = () => { setForm({ name: '', description: '', price: '', imageUrl: '' }); setModal({ mode: 'create' }); };
  const openEdit = (item) => { setForm({ name: item.name, description: item.description || '', price: item.price, imageUrl: item.imageUrl || '' }); setModal({ mode: 'edit', item }); };

  const handleSave = async () => {
    try {
      const body = { ...form, price: Number(form.price) };
      if (modal.mode === 'create') {
        await api.post('/admin/dishes', body);
        toast.success('Tạo món thành công');
      } else {
        await api.put(`/admin/dishes/${modal.item.id}`, body);
        toast.success('Cập nhật thành công');
      }
      setModal(null);
      load();
    } catch (err) { toast.error(String(err)); }
  };

  const handleDelete = async (id) => {
    if (!window.confirm('Xác nhận xoá món?')) return;
    try { await api.delete(`/admin/dishes/${id}`); toast.success('Đã xoá'); load(); } catch (err) { toast.error(String(err)); }
  };

  const toggleActive = async (item) => {
    try {
      await api.put(`/admin/dishes/${item.id}`, { isActive: !item.isActive });
      toast.success(item.isActive ? 'Đã đánh dấu hết món' : 'Đã mở bán');
      load();
    } catch (err) { toast.error(String(err)); }
  };

  const filtered = items.filter((i) => i.name.toLowerCase().includes(search.toLowerCase()));

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Món ăn</h1>
        <button className="pill-btn pill-btn-primary" onClick={openCreate}><FiPlus /> Thêm mới</button>
      </div>
      <div className="search-row">
        <div className="search-input"><FiSearch size={18} /><input placeholder="Tìm món ăn..." value={search} onChange={(e) => setSearch(e.target.value)} /></div>
      </div>
      <table>
        <thead><tr><th>Ảnh</th><th>Tên</th><th>Giá</th><th>Trạng thái</th><th style={{ width: 120 }}>Thao tác</th></tr></thead>
        <tbody>
          {filtered.map((item) => (
            <tr key={item.id}>
              <td>{item.imageUrl ? <img src={item.imageUrl} alt="" style={{ width: 48, height: 48, borderRadius: 8, objectFit: 'cover' }} /> : '-'}</td>
              <td className="bold-italic">{item.name}</td>
              <td>{fmt(item.price)}</td>
              <td>
                <select
                  value={item.isActive ? 'active' : 'inactive'}
                  onChange={() => toggleActive(item)}
                  style={{
                    padding: '4px 8px',
                    borderRadius: 8,
                    border: '1px solid #ddd',
                    fontWeight: 600,
                    color: item.isActive ? '#34A853' : '#E54D4D',
                    backgroundColor: item.isActive ? '#E6F4EA' : '#FCE8E8',
                    cursor: 'pointer',
                  }}
                >
                  <option value="active" style={{ color: '#34A853' }}>Còn món</option>
                  <option value="inactive" style={{ color: '#E54D4D' }}>Hết món</option>
                </select>
              </td>
              <td>
                <button onClick={() => openEdit(item)} style={{ border: 'none', background: 'none', cursor: 'pointer', marginRight: 8 }}><FiEdit2 color="#0084FF" /></button>
                <button onClick={() => handleDelete(item.id)} style={{ border: 'none', background: 'none', cursor: 'pointer' }}><FiTrash2 color="#E54D4D" /></button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>

      {modal && (
        <div className="modal-overlay" onClick={() => setModal(null)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()}>
            <h2 className="modal-title">{modal.mode === 'create' ? 'Thêm món ăn' : 'Cập nhật món ăn'}</h2>
            <div className="form-group"><label>Tên món</label><input value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} /></div>
            <div className="form-group"><label>Giá (VNĐ)</label><input type="number" value={form.price} onChange={(e) => setForm({ ...form, price: e.target.value })} /></div>
            <div className="form-group"><label>URL ảnh</label><input value={form.imageUrl} onChange={(e) => setForm({ ...form, imageUrl: e.target.value })} /></div>
            <div className="form-group"><label>Mô tả</label><textarea rows={3} value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} /></div>
            <div style={{ display: 'flex', gap: 12, marginTop: 20 }}>
              <button className="pill-btn pill-btn-outline" onClick={() => setModal(null)}>Huỷ</button>
              <button className="pill-btn pill-btn-primary" onClick={handleSave}>Lưu</button>
              {modal.mode === 'edit' && (
                <button className="pill-btn pill-btn-accent" style={{ textDecoration: 'underline' }} onClick={() => { setModal(null); handleDelete(modal.item.id); }}>Xoá món</button>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
