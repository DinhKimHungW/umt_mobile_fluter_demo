import { useState } from 'react';
import { useAuth } from '../context/AuthContext';
import { useNavigate, Navigate } from 'react-router-dom';
import toast from 'react-hot-toast';
import api from '../services/api';

export default function LoginPage() {
  const { user, login } = useAuth();
  const navigate = useNavigate();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);

  // Forgot password state
  const [forgotMode, setForgotMode] = useState(null); // null | 'email' | 'code'
  const [fpEmail, setFpEmail] = useState('');
  const [fpCode, setFpCode] = useState('');
  const [fpPassword, setFpPassword] = useState('');
  const [fpConfirm, setFpConfirm] = useState('');
  const [fpLoading, setFpLoading] = useState(false);

  if (user) return <Navigate to="/" replace />;

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!email.trim()) { toast.error('Vui lòng nhập email'); return; }
    if (!password) { toast.error('Vui lòng nhập mật khẩu'); return; }
    setLoading(true);
    try {
      await login(email, password);
      toast.success('Đăng nhập thành công!');
      navigate('/');
    } catch (err) {
      toast.error(typeof err === 'string' ? err : err.message || 'Sai email hoặc mật khẩu');
    }
    setLoading(false);
  };

  const handleSendCode = async (e) => {
    e.preventDefault();
    if (!fpEmail.trim()) { toast.error('Vui lòng nhập email'); return; }
    setFpLoading(true);
    try {
      await api.post('/auth/forgot-password', { email: fpEmail.trim() });
      toast.success('Mã xác nhận đã được gửi đến email của bạn');
      setForgotMode('code');
    } catch (err) {
      toast.error(typeof err === 'string' ? err : err.message || 'Có lỗi xảy ra');
    }
    setFpLoading(false);
  };

  const handleResetPassword = async (e) => {
    e.preventDefault();
    if (fpCode.length !== 6) { toast.error('Mã xác nhận phải đúng 6 chữ số'); return; }
    if (fpPassword.length < 8) { toast.error('Mật khẩu tối thiểu 8 ký tự'); return; }
    if (!/[a-z]/.test(fpPassword)) { toast.error('Mật khẩu phải chứa ít nhất 1 chữ thường (a-z)'); return; }
    if (!/[A-Z]/.test(fpPassword)) { toast.error('Mật khẩu phải chứa ít nhất 1 chữ hoa (A-Z)'); return; }
    if (!/[0-9]/.test(fpPassword)) { toast.error('Mật khẩu phải chứa ít nhất 1 chữ số (0-9)'); return; }
    if (!/[^a-zA-Z0-9]/.test(fpPassword)) { toast.error('Mật khẩu phải chứa ít nhất 1 ký tự đặc biệt (!@#$...)'); return; }
    if (fpPassword !== fpConfirm) { toast.error('Mật khẩu xác nhận không khớp'); return; }
    setFpLoading(true);
    try {
      await api.post('/auth/reset-password', { email: fpEmail.trim(), code: fpCode, newPassword: fpPassword });
      toast.success('Đổi mật khẩu thành công! Hãy đăng nhập lại.');
      setForgotMode(null);
      setFpEmail(''); setFpCode(''); setFpPassword(''); setFpConfirm('');
    } catch (err) {
      toast.error(typeof err === 'string' ? err : err.message || 'Có lỗi xảy ra');
    }
    setFpLoading(false);
  };

  const closeForgot = () => {
    setForgotMode(null);
    setFpEmail(''); setFpCode(''); setFpPassword(''); setFpConfirm('');
  };

  return (
    <div className="login-page">
      <form className="login-card" onSubmit={handleSubmit}>
        <h1>UMT Admin</h1>
        <input type="email" placeholder="Email" value={email} onChange={(e) => setEmail(e.target.value)} required autoComplete="email" />
        <input type="password" placeholder="Mật khẩu" value={password} onChange={(e) => setPassword(e.target.value)} required autoComplete="current-password" />
        <button type="submit" className="pill-btn pill-btn-outline" disabled={loading} style={{ marginTop: 8 }}>
          {loading ? 'Đang đăng nhập...' : 'Đăng nhập'}
        </button>
        <div style={{ textAlign: 'center', marginTop: 12 }}>
          <span onClick={() => setForgotMode('email')} style={{ color: '#6CB4EE', cursor: 'pointer', fontSize: 13, textDecoration: 'underline' }}>
            Quên mật khẩu?
          </span>
        </div>
      </form>

      {forgotMode && (
        <div className="modal-overlay" onClick={closeForgot}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()} style={{ maxWidth: 400 }}>
            <h2 className="modal-title">Quên mật khẩu</h2>

            {forgotMode === 'email' && (
              <form onSubmit={handleSendCode}>
                <p style={{ color: '#666', fontSize: 14, marginBottom: 16 }}>Nhập email để nhận mã xác nhận</p>
                <div className="form-group">
                  <label>Email</label>
                  <input type="email" value={fpEmail} onChange={(e) => setFpEmail(e.target.value)} placeholder="Nhập email..." autoFocus required />
                </div>
                <div style={{ display: 'flex', gap: 12, marginTop: 16 }}>
                  <button type="button" className="pill-btn pill-btn-outline" onClick={closeForgot}>Huỷ</button>
                  <button type="submit" className="pill-btn pill-btn-primary" disabled={fpLoading}>
                    {fpLoading ? 'Đang gửi...' : 'Gửi mã xác nhận'}
                  </button>
                </div>
              </form>
            )}

            {forgotMode === 'code' && (
              <form onSubmit={handleResetPassword}>
                <p style={{ color: '#666', fontSize: 14, marginBottom: 16 }}>Nhập mã xác nhận đã gửi đến <strong>{fpEmail}</strong></p>
                <div className="form-group">
                  <label>Mã xác nhận (6 chữ số)</label>
                  <input type="text" maxLength={6} value={fpCode} onChange={(e) => setFpCode(e.target.value.replace(/\D/g, ''))} placeholder="------" style={{ textAlign: 'center', letterSpacing: 8, fontSize: 20 }} autoFocus required />
                </div>
                <div className="form-group">
                  <label>Mật khẩu mới</label>
                  <input type="password" value={fpPassword} onChange={(e) => setFpPassword(e.target.value)} placeholder="Tối thiểu 8 ký tự" required />
                </div>
                <div className="form-group">
                  <label>Xác nhận mật khẩu</label>
                  <input type="password" value={fpConfirm} onChange={(e) => setFpConfirm(e.target.value)} placeholder="Nhập lại mật khẩu mới" required />
                </div>
                <div style={{ display: 'flex', gap: 12, marginTop: 16 }}>
                  <button type="button" className="pill-btn pill-btn-outline" onClick={closeForgot}>Huỷ</button>
                  <button type="submit" className="pill-btn pill-btn-primary" disabled={fpLoading}>
                    {fpLoading ? 'Đang xử lý...' : 'Đổi mật khẩu'}
                  </button>
                </div>
                <div style={{ textAlign: 'center', marginTop: 12 }}>
                  <span onClick={handleSendCode} style={{ color: '#0084FF', cursor: 'pointer', fontSize: 13, textDecoration: 'underline' }}>
                    Gửi lại mã xác nhận
                  </span>
                </div>
              </form>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
