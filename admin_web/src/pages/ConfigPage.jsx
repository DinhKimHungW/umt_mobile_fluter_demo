import { useEffect, useState, useCallback } from 'react';
import api from '../services/api';
import toast from 'react-hot-toast';

export default function ConfigPage() {
  const [configs, setConfigs] = useState([]);
  const [editKey, setEditKey] = useState(null);
  const [editValue, setEditValue] = useState('');

  const load = useCallback(async () => {
    try {
      const res = await api.get('/admin/config');
      setConfigs(res.data || []);
    } catch { /* ignore */ }
  }, []);

  useEffect(() => { load(); }, [load]);

  const handleSave = async (key) => {
    try {
      await api.put('/admin/config', { key, value: editValue });
      toast.success('Cập nhật thành công');
      setEditKey(null);
      load();
    } catch (err) { toast.error(String(err)); }
  };

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Cấu hình hệ thống</h1>
      </div>
      <table>
        <thead><tr><th>Khoá</th><th>Giá trị</th><th style={{ width: 120 }}>Thao tác</th></tr></thead>
        <tbody>
          {configs.map((c) => (
            <tr key={c.key}>
              <td className="bold-italic">{c.key}</td>
              <td>
                {editKey === c.key ? (
                  <input value={editValue} onChange={(e) => setEditValue(e.target.value)} style={{ width: 300 }} />
                ) : (
                  c.value
                )}
              </td>
              <td>
                {editKey === c.key ? (
                  <div style={{ display: 'flex', gap: 8 }}>
                    <button className="pill-btn pill-btn-primary" style={{ padding: '4px 14px', fontSize: 11 }} onClick={() => handleSave(c.key)}>Lưu</button>
                    <button className="pill-btn pill-btn-outline" style={{ padding: '4px 14px', fontSize: 11 }} onClick={() => setEditKey(null)}>Huỷ</button>
                  </div>
                ) : (
                  <button className="pill-btn pill-btn-secondary" style={{ padding: '4px 14px', fontSize: 11 }} onClick={() => { setEditKey(c.key); setEditValue(c.value); }}>Sửa</button>
                )}
              </td>
            </tr>
          ))}
          {configs.length === 0 && <tr><td colSpan={3} style={{ textAlign: 'center', color: '#8E8E93' }}>Chưa có cấu hình</td></tr>}
        </tbody>
      </table>
    </div>
  );
}
