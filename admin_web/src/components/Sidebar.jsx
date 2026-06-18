import { NavLink, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { FiHome, FiShoppingBag, FiUsers, FiImage, FiSettings, FiBarChart2, FiLogOut, FiList, FiCoffee, FiPackage, FiStar } from 'react-icons/fi';

const allLinks = [
  { to: '/', icon: FiHome, label: 'Dashboard', roles: ['ADMIN', 'CANTEEN_STAFF'] },
  { to: '/orders', icon: FiShoppingBag, label: 'Đơn hàng', roles: ['ADMIN', 'CANTEEN_STAFF'] },
  { to: '/categories', icon: FiList, label: 'Danh mục', roles: ['ADMIN'] },
  { to: '/products', icon: FiPackage, label: 'Sản phẩm', roles: ['ADMIN'] },
  { to: '/dishes', icon: FiCoffee, label: 'Món ăn', roles: ['ADMIN'] },
  { to: '/menu', icon: FiCoffee, label: 'Thực đơn', roles: ['ADMIN', 'CANTEEN_STAFF'] },
  { to: '/reviews', icon: FiStar, label: 'Đánh giá', roles: ['ADMIN'] },
  { to: '/users', icon: FiUsers, label: 'Người dùng', roles: ['ADMIN'] },
  { to: '/banners', icon: FiImage, label: 'Banner', roles: ['ADMIN'] },
  { to: '/config', icon: FiSettings, label: 'Cấu hình', roles: ['ADMIN'] },
  { to: '/reports', icon: FiBarChart2, label: 'Báo cáo', roles: ['ADMIN'] },
];

export default function Sidebar() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const links = allLinks.filter((l) => l.roles.includes(user?.role));

  const handleLogout = () => {
    logout();
    navigate('/login');
  };

  return (
    <aside className="sidebar">
      <div className="sidebar-logo">UMT Admin</div>
      <nav className="sidebar-nav">
        {links.map((l) => (
          <NavLink key={l.to} to={l.to} end={l.to === '/'} className={({ isActive }) => `sidebar-link${isActive ? ' active' : ''}`}>
            <l.icon size={18} />
            {l.label}
          </NavLink>
        ))}
      </nav>
      <div className="sidebar-footer">
        <div style={{ marginBottom: 8, fontWeight: 700 }}>{user?.fullName}</div>
        <button onClick={handleLogout} className="sidebar-link" style={{ padding: '8px 0', border: 'none', background: 'none', cursor: 'pointer', width: '100%' }}>
          <FiLogOut size={16} /> Đăng xuất
        </button>
      </div>
    </aside>
  );
}
