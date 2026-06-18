import { useEffect, useState, useCallback } from 'react';
import { FiPlus, FiEdit2, FiTrash2, FiSearch } from 'react-icons/fi';
import api from '../services/api';
import toast from 'react-hot-toast';

export default function CategoriesPage() {
  const [items, setItems] = useState([]);
  const [search, setSearch] = useState('');
  const [modal, setModal] = useState(null); // null | { mode:'create' } | { mode:'edit', item }
  const [form, setForm] = useState({ name: '', description: '' });

  const load = useCallback(async () => {
    try {
      const res = await api.get('/shop/categories');
      setItems(res.data || []);
    } catch { /* ignore */ }
  }, []);

  useEffect(() => { load(); }, [load]);

  const openCreate = () => { setForm({ name: '', description: '' }); setModal({ mode: 'create' }); };
  const openEdit = (item) => { setForm({ name: item.name, description: item.description || '' }); setModal({ mode: 'edit', item }); };

  const handleSave = async () => {
    try {
      if (modal.mode === 'create') {
        await api.post('/admin/categories', form);
        toast.success('Tạo danh mục thành công');
      } else {
        await api.put(`/admin/categories/${modal.item.id}`, form);
        toast.success('Cập nhật thành công');
      }
      setModal(null);
      load();
    } catch (err) { toast.error(String(err)); }
  };

  const handleDelete = async (id) => {
    if (!window.confirm('Xác nhận xoá danh mục này?')) return;
    try {
      await api.delete(`/admin/categories/${id}`);
      toast.success('Đã xoá');
      load();
    } catch (err) { toast.error(String(err)); }
  };

  const filtered = items.filter((i) => i.name.toLowerCase().includes(search.toLowerCase()));

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Danh mục</h1>
        <button className="pill-btn pill-btn-primary" onClick={openCreate}><FiPlus /> Thêm mới</button>
      </div>
      <div className="search-row">
        <div className="search-input"><FiSearch size={18} /><input placeholder="Tìm danh mục..." value={search} onChange={(e) => setSearch(e.target.value)} /></div>
      </div>
      <table>
        <thead><tr><th>Tên</th><th>Mô tả</th><th style={{ width: 100 }}>Thao tác</th></tr></thead>
        <tbody>
          {filtered.map((item) => (
            <tr key={item.id}>
              <td className="bold-italic">{item.name}</td>
              <td>{item.description || '-'}</td>
              <td>
                <button onClick={() => openEdit(item)} style={{ border: 'none', background: 'none', cursor: 'pointer', marginRight: 8 }}><FiEdit2 color="#0084FF" /></button>
                {item.name !== 'Chưa phân loại' && (
                  <button onClick={() => handleDelete(item.id)} style={{ border: 'none', background: 'none', cursor: 'pointer' }}><FiTrash2 color="#E54D4D" /></button>
                )}
              </td>
            </tr>
          ))}
          {filtered.length === 0 && <tr><td colSpan={3} style={{ textAlign: 'center', color: '#8E8E93' }}>Không có danh mục</td></tr>}
        </tbody>
      </table>

      {modal && (
        <div className="modal-overlay" onClick={() => setModal(null)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()}>
            <h2 className="modal-title">{modal.mode === 'create' ? 'Thêm danh mục' : 'Sửa danh mục'}</h2>
            <div className="form-group"><label>Tên danh mục</label><input value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} /></div>
            <div className="form-group"><label>Mô tả</label><textarea rows={3} value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} /></div>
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
