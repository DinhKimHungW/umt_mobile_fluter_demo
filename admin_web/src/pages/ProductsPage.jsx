import { useEffect, useState, useCallback } from 'react';
import { FiPlus, FiEdit2, FiTrash2, FiSearch, FiFolderPlus, FiPackage } from 'react-icons/fi';
import api from '../services/api';
import toast from 'react-hot-toast';

const fmt = (v) => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(v);

/** Tính HSD gần nhất từ tất cả stock batches của sản phẩm */
function getNearestExpiry(item) {
  const batches = (item.variants || []).flatMap((v) => v.stockBatches || []);
  const withExpiry = batches.filter((b) => b.expiryDate && b.quantity > 0);
  if (withExpiry.length === 0) {
    // Check if any batch exists with no expiry (permanent)
    const anyBatch = batches.some((b) => !b.expiryDate && b.quantity > 0);
    return anyBatch ? null : undefined; // null = no expiry needed, undefined = no stock
  }
  withExpiry.sort((a, b) => new Date(a.expiryDate) - new Date(b.expiryDate));
  return new Date(withExpiry[0].expiryDate);
}

export default function ProductsPage() {
  const [items, setItems] = useState([]);
  const [categories, setCategories] = useState([]);
  const [search, setSearch] = useState('');
  const [modal, setModal] = useState(null);
  const [form, setForm] = useState({ name: '', description: '', basePrice: '', imageUrl: '', categoryId: '', stockQuantity: 0, expiryDate: '', hasExpiry: false, variants: [] });
  const [catModal, setCatModal] = useState(false);
  const [catForm, setCatForm] = useState({ name: '', description: '' });
  const [restockModal, setRestockModal] = useState(null);
  const [restockForm, setRestockForm] = useState({ variantId: '', quantity: '', expiryDate: '', hasExpiry: false });

  const load = useCallback(async () => {
    try {
      const [pRes, cRes] = await Promise.all([api.get('/admin/products'), api.get('/shop/categories')]);
      setItems(pRes.data?.data || pRes.data?.products || pRes.data || []);
      setCategories(cRes.data || []);
    } catch { /* ignore */ }
  }, []);

  useEffect(() => { load(); }, [load]);

  const emptyForm = () => ({ name: '', description: '', basePrice: '', imageUrl: '', categoryId: categories[0]?.id || '', stockQuantity: 0, expiryDate: '', hasExpiry: false, variants: [] });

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
    const isDefault = vrs.length === 1 && !vrs[0].size && !vrs[0].color;
    // Detect expiry from stock batches
    const allBatches = vrs.flatMap((v) => v.stockBatches || []);
    const hasExpBatch = allBatches.some((b) => b.expiryDate);
    const firstExpiry = hasExpBatch ? allBatches.find((b) => b.expiryDate)?.expiryDate?.split('T')[0] : '';
    setForm({
      name: item.name,
      description: item.description || '',
      basePrice: item.basePrice,
      imageUrl: item.imageUrl || '',
      categoryId: item.categoryId,
      stockQuantity: isDefault ? (vrs[0].stockQuantity || 0) : 0,
      expiryDate: firstExpiry || '',
      hasExpiry: hasExpBatch,
      variants: isDefault ? [] : vrs.map((v) => ({ size: v.size || '', color: v.color || '', priceModifier: v.priceModifier || 0, stockQuantity: v.stockQuantity || 0 })),
    });
    setModal({ mode: 'edit', item });
  };

  const openRestock = (item) => {
    const vrs = item.variants || [];
    setRestockForm({ variantId: vrs[0]?.id || '', quantity: '', expiryDate: '', hasExpiry: false });
    setRestockModal(item);
  };

  const handleRestock = async () => {
    if (!restockForm.variantId) { toast.error('Vui lòng chọn biến thể'); return; }
    if (!restockForm.quantity || Number(restockForm.quantity) <= 0) { toast.error('Số lượng phải > 0'); return; }
    try {
      await api.post(`/admin/products/${restockModal.id}/restock`, {
        variantId: restockForm.variantId,
        quantity: Number(restockForm.quantity),
        expiryDate: restockForm.hasExpiry && restockForm.expiryDate ? restockForm.expiryDate : null,
      });
      toast.success('Nhập thêm hàng thành công');
      setRestockModal(null);
      load();
    } catch (err) { toast.error(String(err)); }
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
        expiryDate: form.hasExpiry && form.expiryDate ? form.expiryDate : null,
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
        <thead><tr><th>Ảnh</th><th>Tên</th><th>Danh mục</th><th>Giá</th><th>Tồn kho</th><th>HSD gần nhất</th><th>Biến thể</th><th style={{ width: 140 }}>Thao tác</th></tr></thead>
        <tbody>
          {filtered.map((item) => {
            const totalStock = (item.variants || []).reduce((s, v) => s + (v.stockQuantity || 0), 0);
            const nearestExp = getNearestExpiry(item);
            return (
            <tr key={item.id}>
              <td>{item.imageUrl ? <img src={item.imageUrl.split(',')[0].trim()} alt="" style={{ width: 48, height: 48, borderRadius: 8, objectFit: 'cover' }} /> : '-'}</td>
              <td className="bold-italic">{item.name}</td>
              <td>{categories.find((c) => c.id === item.categoryId)?.name || '-'}</td>
              <td>{fmt(item.basePrice)}</td>
              <td><span style={{ fontWeight: 'bold', color: totalStock > 0 ? '#34A853' : '#E54D4D' }}>{totalStock > 0 ? totalStock : '⚠ Hết hàng'}</span></td>
              <td>{nearestExp === undefined ? <span style={{ color: '#8E8E93', fontSize: 12 }}>Chưa có kho</span> : nearestExp === null ? <span style={{ color: '#8E8E93', fontSize: 12 }}>Không HSD</span> : (() => { const expired = nearestExp < new Date(); return <span style={{ fontWeight: 'bold', color: expired ? '#E54D4D' : '#34A853' }}>{expired ? '⚠ Hết hạn' : nearestExp.toLocaleDateString('vi-VN')}</span>; })()}</td>
              <td>{item.variants?.length || 0}</td>
              <td>
                <button onClick={() => openRestock(item)} title="Nhập thêm hàng" style={{ border: 'none', background: 'none', cursor: 'pointer', marginRight: 4 }}><FiPackage color="#FF9500" /></button>
                <button onClick={() => openEdit(item)} style={{ border: 'none', background: 'none', cursor: 'pointer', marginRight: 4 }}><FiEdit2 color="#0084FF" /></button>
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
              <div className="form-group" style={{ gridColumn: '1/3' }}>
                <label style={{ display: 'flex', alignItems: 'center', gap: 10, cursor: 'pointer' }}>
                  <span>Có hạn sử dụng?</span>
                  <div onClick={() => setForm({ ...form, hasExpiry: !form.hasExpiry, expiryDate: !form.hasExpiry ? form.expiryDate : '' })} style={{ width: 44, height: 24, borderRadius: 12, background: form.hasExpiry ? '#34A853' : '#ccc', position: 'relative', cursor: 'pointer', transition: 'background 0.2s', flexShrink: 0 }}>
                    <div style={{ width: 20, height: 20, borderRadius: 10, background: '#fff', position: 'absolute', top: 2, left: form.hasExpiry ? 22 : 2, transition: 'left 0.2s', boxShadow: '0 1px 3px rgba(0,0,0,0.2)' }} />
                  </div>
                  <span style={{ fontSize: 12, color: form.hasExpiry ? '#34A853' : '#8E8E93', fontWeight: 600, fontStyle: 'italic' }}>{form.hasExpiry ? 'Sản phẩm có HSD' : 'Không có HSD (VD: sổ tay, balo...)'}</span>
                </label>
                {form.hasExpiry && (
                  <input type="date" value={form.expiryDate} onChange={(e) => setForm({ ...form, expiryDate: e.target.value })} style={{ marginTop: 8 }} />
                )}
              </div>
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
      {restockModal && (
        <div className="modal-overlay" onClick={() => setRestockModal(null)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()} style={{ maxWidth: 500 }}>
            <h2 className="modal-title">Nhập thêm hàng — {restockModal.name}</h2>
            <div className="form-group">
              <label>Chọn biến thể *</label>
              <select value={restockForm.variantId} onChange={(e) => setRestockForm({ ...restockForm, variantId: e.target.value })}>
                {(restockModal.variants || []).map((v) => (
                  <option key={v.id} value={v.id}>
                    {[v.size, v.color].filter(Boolean).join(' / ') || 'Mặc định'} — Kho: {v.stockQuantity}
                  </option>
                ))}
              </select>
            </div>
            <div className="form-group">
              <label>Số lượng nhập thêm *</label>
              <input type="number" min="1" value={restockForm.quantity} onChange={(e) => setRestockForm({ ...restockForm, quantity: e.target.value })} placeholder="VD: 50" />
            </div>
            <div className="form-group">
              <label style={{ display: 'flex', alignItems: 'center', gap: 10, cursor: 'pointer' }}>
                <span>Lô hàng có HSD?</span>
                <div onClick={() => setRestockForm({ ...restockForm, hasExpiry: !restockForm.hasExpiry, expiryDate: !restockForm.hasExpiry ? restockForm.expiryDate : '' })} style={{ width: 44, height: 24, borderRadius: 12, background: restockForm.hasExpiry ? '#34A853' : '#ccc', position: 'relative', cursor: 'pointer', transition: 'background 0.2s', flexShrink: 0 }}>
                  <div style={{ width: 20, height: 20, borderRadius: 10, background: '#fff', position: 'absolute', top: 2, left: restockForm.hasExpiry ? 22 : 2, transition: 'left 0.2s', boxShadow: '0 1px 3px rgba(0,0,0,0.2)' }} />
                </div>
              </label>
              {restockForm.hasExpiry && (
                <input type="date" value={restockForm.expiryDate} onChange={(e) => setRestockForm({ ...restockForm, expiryDate: e.target.value })} style={{ marginTop: 8 }} />
              )}
            </div>
            {/* Hiện các lô hàng hiện tại của biến thể đang chọn */}
            {restockForm.variantId && (() => {
              const variant = (restockModal.variants || []).find((v) => v.id === restockForm.variantId);
              const batches = (variant?.stockBatches || []).filter((b) => b.quantity > 0);
              if (batches.length === 0) return null;
              return (
                <div style={{ marginTop: 8, padding: 12, background: '#f7f8fa', borderRadius: 8, fontSize: 13 }}>
                  <strong style={{ fontSize: 12, color: '#1B2A4E' }}>Các lô hàng hiện tại:</strong>
                  <table style={{ width: '100%', marginTop: 6, fontSize: 12 }}>
                    <thead><tr><th style={{ textAlign: 'left' }}>SL</th><th style={{ textAlign: 'left' }}>HSD</th><th style={{ textAlign: 'left' }}>Ngày nhập</th></tr></thead>
                    <tbody>
                      {batches.map((b) => {
                        const exp = b.expiryDate ? new Date(b.expiryDate) : null;
                        const expired = exp && exp < new Date();
                        return (
                          <tr key={b.id}>
                            <td>{b.quantity}</td>
                            <td>{exp ? <span style={{ color: expired ? '#E54D4D' : '#34A853', fontWeight: 600 }}>{expired ? '⚠ Hết hạn' : exp.toLocaleDateString('vi-VN')}</span> : 'Không HSD'}</td>
                            <td>{new Date(b.createdAt).toLocaleDateString('vi-VN')}</td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>
              );
            })()}
            <div style={{ display: 'flex', gap: 12, marginTop: 20 }}>
              <button className="pill-btn pill-btn-outline" onClick={() => setRestockModal(null)}>Huỷ</button>
              <button className="pill-btn pill-btn-primary" onClick={handleRestock}>Nhập hàng</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
