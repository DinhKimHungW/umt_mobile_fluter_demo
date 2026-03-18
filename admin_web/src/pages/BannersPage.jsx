import { useEffect, useState, useCallback } from 'react';
import { FiPlus, FiEdit2, FiTrash2 } from 'react-icons/fi';
import api from '../services/api';
import toast from 'react-hot-toast';

export default function BannersPage() {
  const [items, setItems] = useState([]);
  const [modal, setModal] = useState(null);
  const [form, setForm] = useState({ title: '', imageUrl: '', linkUrl: '', isActive: true, sortOrder: 0 });

  const load = useCallback(async () => {
    try {
      const res = await api.get('/admin/banners');
      setItems(res.data || []);
    } catch { /* ignore */ }
  }, []);

  useEffect(() => { load(); }, [load]);

  const openCreate = () => { setForm({ title: '', imageUrl: '', linkUrl: '', isActive: true, sortOrder: 0 }); setModal({ mode: 'create' }); };
  const openEdit = (item) => { setForm({ title: item.title || '', imageUrl: item.imageUrl, linkUrl: item.linkUrl || '', isActive: item.isActive, sortOrder: item.sortOrder || 0 }); setModal({ mode: 'edit', item }); };

  const handleSave = async () => {
    try {
      const body = { ...form, sortOrder: Number(form.sortOrder) };
      if (modal.mode === 'create') {
        await api.post('/admin/banners', body);
        toast.success('Tạo banner thành công');
      } else {
        await api.put(`/admin/banners/${modal.item.id}`, body);
        toast.success('Cập nhật thành công');
      }
      setModal(null);
      load();
    } catch (err) { toast.error(String(err)); }
  };

  const handleDelete = async (id) => {
    if (!window.confirm('Xác nhận xoá banner?')) return;
    try { await api.delete(`/admin/banners/${id}`); toast.success('Đã xoá'); load(); } catch (err) { toast.error(String(err)); }
  };

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Banner</h1>
        <button className="pill-btn pill-btn-primary" onClick={openCreate}><FiPlus /> Thêm mới</button>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(300px, 1fr))', gap: 16 }}>
        {items.map((item) => (
          <div key={item.id} className="card-bordered">
            {item.imageUrl && <img src={item.imageUrl} alt="" style={{ width: '100%', height: 160, objectFit: 'cover', borderRadius: 8, marginBottom: 12 }} />}
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <div>
                <div className="bold-italic">{item.title || 'Banner'}</div>
                <span className={`status-dot ${item.isActive ? 'active' : 'inactive'}`} />{item.isActive ? 'Đang hiện' : 'Đã ẩn'}
              </div>
              <div>
                <button onClick={() => openEdit(item)} style={{ border: 'none', background: 'none', cursor: 'pointer', marginRight: 8 }}><FiEdit2 color="#0084FF" /></button>
                <button onClick={() => handleDelete(item.id)} style={{ border: 'none', background: 'none', cursor: 'pointer' }}><FiTrash2 color="#E54D4D" /></button>
              </div>
            </div>
          </div>
        ))}
      </div>

      {modal && (
        <div className="modal-overlay" onClick={() => setModal(null)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()}>
            <h2 className="modal-title">{modal.mode === 'create' ? 'Thêm banner' : 'Sửa banner'}</h2>
            <div className="form-group"><label>Tiêu đề</label><input value={form.title} onChange={(e) => setForm({ ...form, title: e.target.value })} /></div>
            <div className="form-group"><label>URL ảnh</label><input value={form.imageUrl} onChange={(e) => setForm({ ...form, imageUrl: e.target.value })} /></div>
            <div className="form-group"><label>URL liên kết</label><input value={form.linkUrl} onChange={(e) => setForm({ ...form, linkUrl: e.target.value })} /></div>
            <div className="form-group"><label>Thứ tự</label><input type="number" value={form.sortOrder} onChange={(e) => setForm({ ...form, sortOrder: e.target.value })} /></div>
            <div className="form-group">
              <label><input type="checkbox" checked={form.isActive} onChange={(e) => setForm({ ...form, isActive: e.target.checked })} style={{ width: 'auto', marginRight: 8 }} />Hiển thị</label>
            </div>
            <div style={{ display: 'flex', gap: 12, marginTop: 20 }}>
              <button className="pill-btn pill-btn-outline" onClick={() => setModal(null)}>Huỷ</button>
              <button className="pill-btn pill-btn-primary" onClick={handleSave}>Lưu</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
