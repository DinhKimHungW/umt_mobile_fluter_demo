import { useEffect, useState, useCallback } from 'react';
import { FiPlus, FiEdit2, FiTrash2, FiSearch, FiFolderPlus } from 'react-icons/fi';
import api from '../services/api';
import toast from 'react-hot-toast';

const fmt = (v) => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(v);

export default function ProductsPage() {
  const [items, setItems] = useState([]);
  const [categories, setCategories] = useState([]);
  const [search, setSearch] = useState('');
  const [modal, setModal] = useState(null);
  const [form, setForm] = useState({ name: '', description: '', basePrice: '', imageUrl: '', categoryId: '', stockQuantity: 0, expiryDate: '', variants: [] });
  const [catModal, setCatModal] = useState(false);
  const [catForm, setCatForm] = useState({ name: '', description: '' });

  const load = useCallback(async () => {
    try {
      const [pRes, cRes] = await Promise.all([api.get('/shop/products'), api.get('/shop/categories')]);
      setItems(pRes.data?.products || pRes.data || []);
      setCategories(cRes.data || []);
    } catch { /* ignore */ }
  }, []);

  useEffect(() => { load(); }, [load]);

  const emptyForm = () => ({ name: '', description: '', basePrice: '', imageUrl: '', categoryId: categories[0]?.id || '', stockQuantity: 0, expiryDate: '', variants: [] });

  const openCatModal = () => { setCatForm({ name: '', description: '' }); setCatModal(true); };
  const handleCreateCategory = async () => {
    if (!catForm.name.trim()) { toast.error('Tên danh mục không được để trống'); return; }
    try {
      const res = await api.post('/admin/categories', { name: catForm.name.trim(), description: catForm.description.trim() || undefined });
      toast.success('Tạo danh mục thành công');
      const [cRes] = await Promise.all([api.get('/shop/categories')]);
      setCategories(cRes.data || []);
      const newId = res.data?.id;
      if (newId && modal) setForm((f) => ({ ...f, categoryId: newId }));
      setCatModal(false);
    } catch (err) { toast.error(String(err)); }
  };


  const openCreate = () => { setForm(emptyForm()); setModal({ mode: 'create' }); };
  const openEdit = (item) => {
    const vrs = item.variants || [];
    // Detect "default" variant: exactly 1 variant with no size/color
    const isDefault = vrs.length === 1 && !vrs[0].size && !vrs[0].color;
    setForm({
      name: item.name,
      description: item.description || '',
      basePrice: item.basePrice,
      imageUrl: item.imageUrl || '',
      categoryId: item.categoryId,
      stockQuantity: isDefault ? (vrs[0].stockQuantity || 0) : 0,
      expiryDate: item.expiryDate ? item.expiryDate.split('T')[0] : '',
      variants: isDefault ? [] : vrs.map((v) => ({ size: v.size || '', color: v.color || '', priceModifier: v.priceModifier || 0, stockQuantity: v.stockQuantity || 0 })),
    });
    setModal({ mode: 'edit', item });
  };

  const handleSave = async () => {
    if (!form.name.trim()) { toast.error('Vui lòng nhập tên sản phẩm'); return; }
    if (!form.categoryId) { toast.error('Vui lòng chọn danh mục'); return; }
    if (!form.basePrice || Number(form.basePrice) < 0) { toast.error('Vui lòng nhập giá hợp lệ'); return; }
    try {
      const body = {
        ...form,
        basePrice: Number(form.basePrice),
        imageUrl: form.imageUrl || undefined,
        stockQuantity: form.variants.length === 0 ? Number(form.stockQuantity || 0) : undefined,
        expiryDate: form.expiryDate || null,
        variants: form.variants.length > 0 ? form.variants.map((v) => ({ size: v.size || undefined, color: v.color || undefined, priceModifier: Number(v.priceModifier || 0), stockQuantity: Number(v.stockQuantity || 0) })) : [],
      };
      if (modal.mode === 'create') {
        await api.post('/admin/products', body);
        toast.success('Tạo sản phẩm thành công');
      } else {
        await api.put(`/admin/products/${modal.item.id}`, body);
        toast.success('Cập nhật thành công');
      }
      setModal(null);
      load();
    } catch (err) { toast.error(String(err)); }
  };

  const handleDelete = async (id) => {
    if (!window.confirm('Xác nhận xoá sản phẩm?')) return;
    try { await api.delete(`/admin/products/${id}`); toast.success('Đã xoá'); load(); } catch (err) { toast.error(String(err)); }
  };

  const addVariant = () => setForm({ ...form, variants: [...form.variants, { size: '', color: '', priceModifier: 0, stockQuantity: 0 }] });
  const updateVariant = (i, field, val) => {
    const v = [...form.variants];
    v[i] = { ...v[i], [field]: val };
    setForm({ ...form, variants: v });
  };
  const removeVariant = (i) => setForm({ ...form, variants: form.variants.filter((_, idx) => idx !== i) });

  const filtered = items.filter((i) => i.name.toLowerCase().includes(search.toLowerCase()));

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Sản phẩm</h1>
        <div style={{ display: 'flex', gap: 8 }}>
          <button className="pill-btn pill-btn-secondary" onClick={openCatModal}><FiFolderPlus /> Thêm danh mục</button>
          <button className="pill-btn pill-btn-primary" onClick={openCreate}><FiPlus /> Thêm mới</button>
        </div>
      </div>
      <div className="search-row">
        <div className="search-input"><FiSearch size={18} /><input placeholder="Tìm sản phẩm..." value={search} onChange={(e) => setSearch(e.target.value)} /></div>
      </div>
      <table>
        <thead><tr><th>Ảnh</th><th>Tên</th><th>Danh mục</th><th>Giá</th><th>Tồn kho</th><th>HSD</th><th>Biến thể</th><th style={{ width: 100 }}>Thao tác</th></tr></thead>
        <tbody>
          {filtered.map((item) => {
            const totalStock = (item.variants || []).reduce((s, v) => s + (v.stockQuantity || 0), 0);
            return (
            <tr key={item.id}>
              <td>{item.imageUrl ? <img src={item.imageUrl.split(',')[0].trim()} alt="" style={{ width: 48, height: 48, borderRadius: 8, objectFit: 'cover' }} /> : '-'}</td>
              <td className="bold-italic">{item.name}</td>
              <td>{categories.find((c) => c.id === item.categoryId)?.name || '-'}</td>
              <td>{fmt(item.basePrice)}</td>
              <td><span style={{ fontWeight: 'bold', color: totalStock > 0 ? '#34A853' : '#E54D4D' }}>{totalStock > 0 ? totalStock : '⚠ Hết hàng'}</span></td>
              <td>{item.expiryDate ? (() => { const d = new Date(item.expiryDate); const expired = d < new Date(); return <span style={{ fontWeight: 'bold', color: expired ? '#E54D4D' : '#34A853' }}>{expired ? '⚠ Hết hạn' : d.toLocaleDateString('vi-VN')}</span>; })() : '-'}</td>
              <td>{item.variants?.length || 0}</td>
              <td>
                <button onClick={() => openEdit(item)} style={{ border: 'none', background: 'none', cursor: 'pointer', marginRight: 8 }}><FiEdit2 color="#0084FF" /></button>
                <button onClick={() => handleDelete(item.id)} style={{ border: 'none', background: 'none', cursor: 'pointer' }}><FiTrash2 color="#E54D4D" /></button>
              </td>
            </tr>
            );
          })}
        </tbody>
      </table>

      {modal && (
        <div className="modal-overlay" onClick={() => setModal(null)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()} style={{ maxWidth: 640 }}>
            <h2 className="modal-title">{modal.mode === 'create' ? 'Thêm sản phẩm' : 'Cập nhật sản phẩm'}</h2>
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
              <div className="form-group" style={{ gridColumn: '1/3' }}><label>Tên sản phẩm</label><input value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} /></div>
              <div className="form-group"><label>Giá gốc (VNĐ)</label><input type="number" value={form.basePrice} onChange={(e) => setForm({ ...form, basePrice: e.target.value })} /></div>
              <div className="form-group"><label>Danh mục</label>
                <div style={{ display: 'flex', gap: 6, alignItems: 'center' }}>
                  <select style={{ flex: 1 }} value={form.categoryId} onChange={(e) => setForm({ ...form, categoryId: e.target.value })}>
                    <option value="">Chọn...</option>
                    {categories.map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}
                  </select>
                  <button type="button" title="Thêm danh mục mới" onClick={openCatModal} style={{ background: '#0084FF', color: '#fff', border: 'none', borderRadius: 8, width: 36, height: 36, cursor: 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}><FiPlus size={18} /></button>
                </div>
              </div>
              <div className="form-group" style={{ gridColumn: '1/3' }}><label>URL ảnh (nhiều ảnh phân tách bởi dấu phẩy)</label><textarea rows={2} placeholder="https://url1.jpg, https://url2.jpg" value={form.imageUrl} onChange={(e) => setForm({ ...form, imageUrl: e.target.value })} /></div>
              {form.imageUrl && (
                <div style={{ gridColumn: '1/3', display: 'flex', gap: 8, flexWrap: 'wrap' }}>
                  {form.imageUrl.split(',').map((u, i) => u.trim()).filter(u => u).map((u, i) => (
                    <img key={i} src={u} alt="" style={{ width: 64, height: 64, borderRadius: 8, objectFit: 'cover', border: '1px solid #ddd' }} onError={(e) => { e.target.style.display = 'none'; }} />
                  ))}
                </div>
              )}
              <div className="form-group" style={{ gridColumn: '1/3' }}><label>Mô tả</label><textarea rows={3} value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} /></div>
              <div className="form-group"><label>Hạn sử dụng</label><input type="date" value={form.expiryDate} onChange={(e) => setForm({ ...form, expiryDate: e.target.value })} /></div>
              {form.variants.length === 0 && (
                <div className="form-group"><label>Tồn kho</label><input type="number" min="0" value={form.stockQuantity} onChange={(e) => setForm({ ...form, stockQuantity: e.target.value })} placeholder="Số lượng trong kho" /></div>
              )}
            </div>

            <div style={{ marginTop: 16 }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 }}>
                <span className="bold-italic" style={{ color: '#1B2A4E' }}>Biến thể</span>
                <button className="pill-btn pill-btn-secondary" style={{ padding: '6px 16px', fontSize: 12 }} onClick={addVariant}><FiPlus size={14} /> Thêm</button>
              </div>
              {form.variants.map((v, i) => (
                <div key={i} style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr 1fr auto', gap: 8, marginBottom: 8, alignItems: 'end' }}>
                  <div className="form-group" style={{ margin: 0 }}><label style={{ fontSize: 11 }}>Size</label><input value={v.size || ''} onChange={(e) => updateVariant(i, 'size', e.target.value)} /></div>
                  <div className="form-group" style={{ margin: 0 }}><label style={{ fontSize: 11 }}>Màu</label><input value={v.color || ''} onChange={(e) => updateVariant(i, 'color', e.target.value)} /></div>
                  <div className="form-group" style={{ margin: 0 }}><label style={{ fontSize: 11 }}>+/- Giá</label><input type="number" value={v.priceModifier} onChange={(e) => updateVariant(i, 'priceModifier', e.target.value)} /></div>
                  <div className="form-group" style={{ margin: 0 }}><label style={{ fontSize: 11 }}>Tồn kho</label><input type="number" value={v.stockQuantity} onChange={(e) => updateVariant(i, 'stockQuantity', e.target.value)} /></div>
                  <button onClick={() => removeVariant(i)} style={{ border: 'none', background: 'none', cursor: 'pointer', paddingBottom: 10 }}><FiTrash2 color="#E54D4D" /></button>
                </div>
              ))}
            </div>

            <div style={{ display: 'flex', gap: 12, marginTop: 20 }}>
              <button className="pill-btn pill-btn-outline" onClick={() => setModal(null)}>Huỷ</button>
              <button className="pill-btn pill-btn-primary" onClick={handleSave}>
                {modal.mode === 'create' ? 'Tạo mới' : 'Cập nhật'}
              </button>
              {modal.mode === 'edit' && (
                <button className="pill-btn pill-btn-accent" style={{ textDecoration: 'underline' }} onClick={() => { setModal(null); handleDelete(modal.item.id); }}>Xoá sản phẩm</button>
              )}
            </div>
          </div>
        </div>
      )}
      {catModal && (
        <div className="modal-overlay" onClick={() => setCatModal(false)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()} style={{ maxWidth: 420 }}>
            <h2 className="modal-title">Thêm danh mục mới</h2>
            <div className="form-group"><label>Tên danh mục *</label><input autoFocus value={catForm.name} onChange={(e) => setCatForm({ ...catForm, name: e.target.value })} placeholder="Nhập tên danh mục..." /></div>
            <div className="form-group"><label>Mô tả</label><textarea rows={2} value={catForm.description} onChange={(e) => setCatForm({ ...catForm, description: e.target.value })} placeholder="Mô tả (không bắt buộc)" /></div>
            <div style={{ display: 'flex', gap: 12, marginTop: 16 }}>
              <button className="pill-btn pill-btn-outline" onClick={() => setCatModal(false)}>Huỷ</button>
              <button className="pill-btn pill-btn-primary" onClick={handleCreateCategory}>Tạo danh mục</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
