import { useEffect, useState, useCallback } from 'react';
import { FiSearch } from 'react-icons/fi';
import api from '../services/api';
import toast from 'react-hot-toast';

export default function UsersPage() {
  const [users, setUsers] = useState([]);
  const [total, setTotal] = useState(0);
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState('');

  const load = useCallback(async () => {
    try {
      const res = await api.get(`/admin/users?page=${page}&limit=20${search ? `&search=${encodeURIComponent(search)}` : ''}`);
      setUsers(res.data?.users || []);
      setTotal(res.data?.total || 0);
    } catch { /* ignore */ }
  }, [page, search]);

  useEffect(() => { load(); }, [load]);

  const changeRole = async (userId, role) => {
    try {
      await api.patch(`/admin/users/${userId}/role`, { role });
      toast.success('Cập nhật vai trò thành công');
      load();
    } catch (err) { toast.error(String(err)); }
  };

  const toggleStatus = async (user) => {
    try {
      await api.patch(`/admin/users/${user.id}/status`, { isActive: !user.isActive });
      toast.success(user.isActive ? 'Đã khoá tài khoản' : 'Đã mở khoá');
      load();
    } catch (err) { toast.error(String(err)); }
  };

  const totalPages = Math.ceil(total / 20);

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Người dùng ({total})</h1>
      </div>
      <div className="search-row">
        <div className="search-input"><FiSearch size={18} /><input placeholder="Tìm theo tên, email..." value={search} onChange={(e) => { setSearch(e.target.value); setPage(1); }} /></div>
      </div>
      <table>
        <thead>
          <tr><th>Họ tên</th><th>Email</th><th>Vai trò</th><th>Trạng thái</th><th style={{ width: 140 }}>Thao tác</th></tr>
        </thead>
        <tbody>
          {users.map((u) => (
            <tr key={u.id}>
              <td className="bold-italic">{u.fullName}</td>
              <td>{u.email}</td>
              <td>
                <select value={u.role} onChange={(e) => changeRole(u.id, e.target.value)} style={{ width: 'auto', padding: '4px 8px', fontSize: 12 }}>
                  <option value="CUSTOMER">Khách</option>
                  <option value="CANTEEN_STAFF">Nhân viên</option>
                  <option value="ADMIN">Admin</option>
                </select>
              </td>
              <td>
                <span className={`status-dot ${u.isActive ? 'active' : 'inactive'}`} />
                {u.isActive ? 'Hoạt động' : 'Bị khoá'}
              </td>
              <td>
                {u.role === 'ADMIN' ? (
                  <span style={{ fontSize: 11, color: '#8E8E93', fontStyle: 'italic' }}>—</span>
                ) : (
                  <button className={`pill-btn ${u.isActive ? 'pill-btn-accent' : 'pill-btn-secondary'}`} style={{ padding: '4px 14px', fontSize: 11 }} onClick={() => toggleStatus(u)}>
                    {u.isActive ? 'Khoá' : 'Mở khoá'}
                  </button>
                )}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
      {totalPages > 1 && (
        <div style={{ display: 'flex', justifyContent: 'center', gap: 8, marginTop: 16 }}>
          {Array.from({ length: totalPages }, (_, i) => (
            <button key={i} className={`pill-btn ${page === i + 1 ? 'pill-btn-primary' : 'pill-btn-outline'}`} style={{ padding: '6px 14px', fontSize: 12, minWidth: 36 }} onClick={() => setPage(i + 1)}>
              {i + 1}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}
