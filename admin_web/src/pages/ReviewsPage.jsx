import { useEffect, useState, useCallback } from 'react';
import { FiTrash2, FiStar } from 'react-icons/fi';
import api from '../services/api';
import toast from 'react-hot-toast';

export default function ReviewsPage() {
  const [reviews, setReviews] = useState([]);
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [loading, setLoading] = useState(true);

  const load = useCallback(async (p = 1) => {
    setLoading(true);
    try {
      const res = await api.get('/admin/reviews', { params: { page: p, limit: 20 } });
      setReviews(res.data?.reviews || []);
      setTotalPages(res.data?.pagination?.totalPages || 1);
      setPage(p);
    } catch { /* ignore */ }
    setLoading(false);
  }, []);

  useEffect(() => { load(); }, [load]);

  const handleDelete = async (id) => {
    if (!window.confirm('Xác nhận xoá đánh giá này?')) return;
    try {
      await api.delete(`/admin/reviews/${id}`);
      toast.success('Đã xoá đánh giá');
      load(page);
    } catch (err) {
      toast.error(String(err));
    }
  };

  const Stars = ({ count }) => (
    <span style={{ color: '#f59e0b', display: 'inline-flex', gap: 1 }}>
      {Array.from({ length: 5 }, (_, i) => (
        <FiStar key={i} size={14} fill={i < count ? '#f59e0b' : 'none'} />
      ))}
    </span>
  );

  if (loading) return <div style={{ textAlign: 'center', padding: 48 }}>Đang tải...</div>;

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">Đánh giá sản phẩm</h1>
        <span style={{ color: '#6b7280', fontSize: 14 }}>{reviews.length > 0 ? `Trang ${page}/${totalPages}` : ''}</span>
      </div>

      {reviews.length === 0 ? (
        <div style={{ textAlign: 'center', padding: 48, color: '#9ca3af' }}>Chưa có đánh giá nào</div>
      ) : (
        <div className="table-wrapper">
          <table className="data-table">
            <thead>
              <tr>
                <th>Sản phẩm</th>
                <th>Người dùng</th>
                <th>Đánh giá</th>
                <th>Bình luận</th>
                <th>Ngày</th>
                <th style={{ width: 60 }}></th>
              </tr>
            </thead>
            <tbody>
              {reviews.map((r) => (
                <tr key={r.id}>
                  <td>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                      {r.product?.imageUrl && (
                        <img
                          src={`/api/image-proxy?url=${encodeURIComponent(r.product.imageUrl)}`}
                          alt=""
                          style={{ width: 36, height: 36, borderRadius: 6, objectFit: 'cover' }}
                          onError={(e) => { e.target.style.display = 'none'; }}
                        />
                      )}
                      <span style={{ fontWeight: 600 }}>{r.product?.name || '—'}</span>
                    </div>
                  </td>
                  <td>
                    <div>{r.user?.fullName || 'Ẩn danh'}</div>
                    <div style={{ fontSize: 12, color: '#9ca3af' }}>{r.user?.email}</div>
                  </td>
                  <td><Stars count={r.rating} /></td>
                  <td style={{ maxWidth: 300, whiteSpace: 'pre-wrap' }}>{r.comment || '—'}</td>
                  <td style={{ fontSize: 13, color: '#6b7280' }}>
                    {new Date(r.createdAt).toLocaleDateString('vi-VN')}
                  </td>
                  <td>
                    <button
                      className="icon-btn icon-btn-danger"
                      title="Xoá"
                      onClick={() => handleDelete(r.id)}
                    >
                      <FiTrash2 size={15} />
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {totalPages > 1 && (
        <div style={{ display: 'flex', justifyContent: 'center', gap: 8, marginTop: 16 }}>
          <button
            className="pill-btn pill-btn-outline"
            disabled={page <= 1}
            onClick={() => load(page - 1)}
          >
            ← Trước
          </button>
          <button
            className="pill-btn pill-btn-outline"
            disabled={page >= totalPages}
            onClick={() => load(page + 1)}
          >
            Sau →
          </button>
        </div>
      )}
    </div>
  );
}
