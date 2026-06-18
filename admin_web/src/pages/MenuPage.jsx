import { useEffect, useState, useCallback, useRef } from 'react';
import { FiChevronLeft, FiChevronRight, FiPlus, FiX, FiUpload, FiDownload, FiSave, FiSearch, FiCheck } from 'react-icons/fi';
import api from '../services/api';
import toast from 'react-hot-toast';
import dayjs from 'dayjs';
import 'dayjs/locale/vi';
import weekOfYear from 'dayjs/plugin/weekOfYear';
import * as XLSX from 'xlsx';

dayjs.extend(weekOfYear);
dayjs.locale('vi');

const fmt = (v) => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(v);
const DAY_LABELS = ['Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'Chủ nhật'];

function getMonday(d) {
  const date = dayjs(d);
  const dow = date.day(); // 0=Sun
  return date.subtract(dow === 0 ? 6 : dow - 1, 'day').startOf('day');
}

export default function MenuPage() {
  const [weekStart, setWeekStart] = useState(() => getMonday(new Date()));
  const [weekMenu, setWeekMenu] = useState({});
  const [originalMenu, setOriginalMenu] = useState({});
  const [dishes, setDishes] = useState([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [activePicker, setActivePicker] = useState(null);
  const [pickerSearch, setPickerSearch] = useState('');
  const fileRef = useRef(null);

  const weekDays = Array.from({ length: 7 }, (_, i) => weekStart.add(i, 'day'));
  const weekEnd = weekStart.add(6, 'day');
  const hasChanges = JSON.stringify(weekMenu) !== JSON.stringify(originalMenu);

  /* ── Load data ──────────────────────────── */
  const loadData = useCallback(async () => {
    setLoading(true);
    try {
      const from = weekStart.format('YYYY-MM-DD');
      const to = weekEnd.format('YYYY-MM-DD');
      const [menuRes, dishRes] = await Promise.all([
        api.get(`/canteen/menu?startDate=${from}&endDate=${to}`),
        api.get('/admin/dishes'),
      ]);
      const menuData = {};
      for (const md of menuRes.data || []) {
        const dateKey = dayjs(md.date).format('YYYY-MM-DD');
        menuData[dateKey] = (md.dishes || []).map((d) => d.dishId || d.dish?.id);
      }
      setWeekMenu(menuData);
      setOriginalMenu(menuData);
      setDishes(dishRes.data || []);
    } catch { /* ignore */ }
    setLoading(false);
  }, [weekStart]);

  useEffect(() => { loadData(); }, [loadData]);

  /* ── Click-outside to close picker ──────── */
  useEffect(() => {
    const handler = (e) => {
      if (!activePicker) return;
      if (e.target.closest('.menu-picker-panel')) return;
      if (e.target.closest('.menu-picker-btn')) return;
      setActivePicker(null);
    };
    document.addEventListener('mousedown', handler);
    return () => document.removeEventListener('mousedown', handler);
  }, [activePicker]);

  /* ── Dish toggle helpers ────────────────── */
  const toggleDish = (dateKey, dishId) => {
    setWeekMenu((prev) => {
      const list = prev[dateKey] || [];
      const next = list.includes(dishId) ? list.filter((id) => id !== dishId) : [...list, dishId];
      return { ...prev, [dateKey]: next };
    });
  };

  const removeDish = (dateKey, dishId) => {
    setWeekMenu((prev) => ({ ...prev, [dateKey]: (prev[dateKey] || []).filter((id) => id !== dishId) }));
  };

  /* ── Save week ──────────────────────────── */
  const handleSaveWeek = async () => {
    setSaving(true);
    try {
      const weekData = weekDays.map((day) => ({
        date: day.format('YYYY-MM-DD'),
        dishIds: weekMenu[day.format('YYYY-MM-DD')] || [],
      }));
      await api.post('/admin/menu/week', { weekData });
      toast.success('Lưu thực đơn tuần thành công!');
      loadData();
    } catch (err) {
      toast.error(String(err));
    }
    setSaving(false);
  };

  /* ── Excel import ───────────────────────── */
  const handleImportExcel = (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = (evt) => {
      try {
        const wb = XLSX.read(evt.target.result, { type: 'array' });
        const ws = wb.Sheets[wb.SheetNames[0]];
        const rows = XLSX.utils.sheet_to_json(ws, { header: 1 });
        const dishMap = new Map(dishes.map((d) => [d.name.toLowerCase().trim(), d.id]));
        const newMenu = {};
        const warnings = [];

        for (let i = 1; i < rows.length; i++) {
          const row = rows[i];
          if (!row || !row[0]) continue;
          let dateStr = '';
          const cell = row[0];
          if (typeof cell === 'number') {
            const ed = XLSX.SSF.parse_date_code(cell);
            dateStr = `${ed.y}-${String(ed.m).padStart(2, '0')}-${String(ed.d).padStart(2, '0')}`;
          } else {
            const parsed = dayjs(String(cell).trim());
            dateStr = parsed.isValid() ? parsed.format('YYYY-MM-DD') : '';
          }
          if (!dateStr) { warnings.push(`Dòng ${i + 1}: Không đọc được ngày`); continue; }

          for (let j = 1; j < row.length; j++) {
            const name = String(row[j] || '').trim();
            if (!name) continue;
            const dishId = dishMap.get(name.toLowerCase());
            if (dishId) {
              if (!newMenu[dateStr]) newMenu[dateStr] = [];
              if (!newMenu[dateStr].includes(dishId)) newMenu[dateStr].push(dishId);
            } else {
              warnings.push(`Dòng ${i + 1}: Không tìm thấy món "${name}"`);
            }
          }
        }
        setWeekMenu((prev) => ({ ...prev, ...newMenu }));
        toast.success(`Đã nhập ${Object.values(newMenu).flat().length} món từ Excel`);
        if (warnings.length > 0) toast(warnings.slice(0, 5).join('\n'), { icon: '⚠️', duration: 6000 });
      } catch {
        toast.error('Không đọc được file Excel. Vui lòng kiểm tra định dạng.');
      }
    };
    reader.readAsArrayBuffer(file);
    e.target.value = '';
  };

  /* ── Excel template download ────────────── */
  const handleDownloadTemplate = () => {
    const wb = XLSX.utils.book_new();
    const header = ['Ngày (YYYY-MM-DD)', 'Món 1', 'Món 2', 'Món 3', 'Món 4', 'Món 5', 'Món 6'];
    const rows = [header];
    weekDays.forEach((day) => {
      const key = day.format('YYYY-MM-DD');
      const names = (weekMenu[key] || []).map((id) => dishes.find((d) => d.id === id)?.name || '');
      rows.push([key, ...names]);
    });
    const ws1 = XLSX.utils.aoa_to_sheet(rows);
    ws1['!cols'] = [{ wch: 18 }, ...Array(6).fill({ wch: 22 })];
    XLSX.utils.book_append_sheet(wb, ws1, 'Thực đơn tuần');

    const ref = [['Tên món', 'Giá (VNĐ)', 'Trạng thái']];
    dishes.forEach((d) => ref.push([d.name, d.price, d.isActive ? 'Còn' : 'Hết']));
    const ws2 = XLSX.utils.aoa_to_sheet(ref);
    ws2['!cols'] = [{ wch: 28 }, { wch: 14 }, { wch: 10 }];
    XLSX.utils.book_append_sheet(wb, ws2, 'Danh sách món');
    XLSX.writeFile(wb, `thuc-don-tuan-${weekStart.format('DD-MM-YYYY')}.xlsx`);
  };

  /* ── Helper ─────────────────────────────── */
  const getDish = (id) => dishes.find((d) => d.id === id);
  const totalDishes = weekDays.reduce((s, d) => s + (weekMenu[d.format('YYYY-MM-DD')]?.length || 0), 0);

  /* ── Render ─────────────────────────────── */
  return (
    <div>
      {/* ────── Header ────── */}
      <div className="page-header">
        <div>
          <h1 className="page-title">Thực đơn căn tin</h1>
          <p style={{ color: 'var(--text-light)', fontSize: 13, marginTop: 4 }}>
            Lên thực đơn theo tuần — {totalDishes} món đã xếp
          </p>
        </div>
        <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
          <button className="pill-btn pill-btn-outline" onClick={handleDownloadTemplate} style={{ fontSize: 13, padding: '8px 16px' }}>
            <FiDownload /> Tải mẫu Excel
          </button>
          <label className="pill-btn pill-btn-outline" style={{ fontSize: 13, padding: '8px 16px', cursor: 'pointer' }}>
            <FiUpload /> Nhập Excel
            <input ref={fileRef} type="file" accept=".xlsx,.xls,.csv" onChange={handleImportExcel} style={{ display: 'none' }} />
          </label>
          <button className="pill-btn pill-btn-primary" onClick={handleSaveWeek} disabled={!hasChanges || saving} style={{ fontSize: 13, padding: '8px 20px' }}>
            <FiSave /> {saving ? 'Đang lưu...' : 'Lưu thực đơn tuần'}
          </button>
        </div>
      </div>

      {/* ────── Week navigator ────── */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 20, marginBottom: 20, padding: '14px 0' }}>
        <button onClick={() => setWeekStart((s) => s.subtract(7, 'day'))} style={{
          width: 38, height: 38, borderRadius: '50%', border: '2px solid var(--primary)', background: 'var(--white)',
          cursor: 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center',
        }}><FiChevronLeft size={20} /></button>
        <div style={{ textAlign: 'center' }}>
          <span className="bold-italic" style={{ fontSize: 17, color: 'var(--primary)' }}>
            {weekStart.format('DD/MM/YYYY')} — {weekEnd.format('DD/MM/YYYY')}
          </span>
          <div style={{ fontSize: 12, color: 'var(--text-light)', marginTop: 2 }}>
            Tuần {weekStart.week()} • {weekStart.format('MMMM YYYY')}
          </div>
        </div>
        <button onClick={() => setWeekStart((s) => s.add(7, 'day'))} style={{
          width: 38, height: 38, borderRadius: '50%', border: '2px solid var(--primary)', background: 'var(--white)',
          cursor: 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center',
        }}><FiChevronRight size={20} /></button>
      </div>

      {/* ────── Unsaved indicator ────── */}
      {hasChanges && (
        <div style={{
          background: '#FFF8E1', border: '1px solid #FFD54F', borderRadius: 10, padding: '10px 16px', marginBottom: 16,
          fontSize: 13, fontWeight: 600, display: 'flex', alignItems: 'center', gap: 8,
        }}>
          ⚠️ Có thay đổi chưa lưu. Nhấn <strong>"Lưu thực đơn tuần"</strong> để cập nhật.
        </div>
      )}

      {/* ────── Day cards ────── */}
      {loading ? (
        <div style={{ textAlign: 'center', padding: 80, color: 'var(--text-light)', fontSize: 15 }}>Đang tải thực đơn...</div>
      ) : (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          {weekDays.map((day, idx) => {
            const dateKey = day.format('YYYY-MM-DD');
            const dayDishIds = weekMenu[dateKey] || [];
            const isToday = day.isSame(dayjs(), 'day');
            const isPast = day.isBefore(dayjs(), 'day');
            const isPickerOpen = activePicker === dateKey;

            return (
              <div key={dateKey} className="card-bordered" style={{
                opacity: isPast ? 0.55 : 1,
                borderColor: isToday ? 'var(--secondary)' : undefined,
                borderWidth: isToday ? 3 : undefined,
                transition: 'all 0.15s',
              }}>
                {/* Day header */}
                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: dayDishIds.length > 0 ? 14 : 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                    <span style={{
                      background: isToday ? 'var(--secondary)' : 'var(--primary)', color: 'var(--white)',
                      padding: '5px 14px', borderRadius: 20, fontSize: 12, fontWeight: 800, fontStyle: 'italic', minWidth: 56, textAlign: 'center',
                    }}>{DAY_LABELS[idx]}</span>
                    <span className="bold-italic" style={{ fontSize: 15, color: 'var(--primary)' }}>{day.format('DD/MM/YYYY')}</span>
                    {isToday && <span style={{
                      background: 'var(--secondary)', color: 'var(--white)', padding: '2px 10px', borderRadius: 20,
                      fontSize: 11, fontWeight: 700,
                    }}>Hôm nay</span>}
                  </div>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 10, position: 'relative' }}>
                    <span style={{ fontSize: 12, color: 'var(--text-light)', fontWeight: 600 }}>{dayDishIds.length} món</span>
                    <button
                      className="menu-picker-btn pill-btn pill-btn-outline"
                      onClick={() => { setActivePicker(isPickerOpen ? null : dateKey); setPickerSearch(''); }}
                      style={{ fontSize: 12, padding: '5px 14px', borderWidth: 1.5 }}
                    ><FiPlus size={14} /> Thêm món</button>

                    {/* ── Dish picker popover ── */}
                    {isPickerOpen && (
                      <div className="menu-picker-panel" style={{
                        position: 'absolute', top: 'calc(100% + 6px)', right: 0, background: 'var(--white)',
                        border: '2px solid var(--primary)', borderRadius: 14, padding: 16, width: 340,
                        boxShadow: '0 12px 36px rgba(0,0,0,0.15)', zIndex: 50,
                      }}>
                        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 10 }}>
                          <span className="bold-italic" style={{ fontSize: 14, color: 'var(--primary)' }}>Chọn món — {DAY_LABELS[idx]}</span>
                          <button onClick={() => setActivePicker(null)} style={{ border: 'none', background: 'none', cursor: 'pointer', padding: 2 }}><FiX size={16} /></button>
                        </div>
                        <div style={{ position: 'relative', marginBottom: 10 }}>
                          <FiSearch style={{ position: 'absolute', left: 10, top: '50%', transform: 'translateY(-50%)', color: 'var(--text-light)' }} size={14} />
                          <input
                            placeholder="Tìm món..."
                            value={pickerSearch}
                            onChange={(e) => setPickerSearch(e.target.value)}
                            style={{ paddingLeft: 32, fontSize: 13, borderWidth: 1.5 }}
                            autoFocus
                          />
                        </div>
                        <div style={{ maxHeight: 260, overflowY: 'auto' }}>
                          {dishes
                            .filter((d) => d.isActive !== false && d.name.toLowerCase().includes(pickerSearch.toLowerCase()))
                            .map((d) => {
                              const checked = dayDishIds.includes(d.id);
                              return (
                                <label key={d.id} style={{
                                  display: 'flex', alignItems: 'center', gap: 10, padding: '8px 6px', cursor: 'pointer',
                                  borderRadius: 8, background: checked ? '#EBF5FF' : 'transparent', transition: 'background 0.1s',
                                  marginBottom: 2,
                                }}
                                  onMouseEnter={(e) => { if (!checked) e.currentTarget.style.background = '#f8f9fc'; }}
                                  onMouseLeave={(e) => { if (!checked) e.currentTarget.style.background = 'transparent'; }}
                                >
                                  <span style={{
                                    width: 20, height: 20, borderRadius: 4, border: checked ? 'none' : '2px solid #ccc',
                                    background: checked ? 'var(--secondary)' : 'transparent', display: 'flex', alignItems: 'center',
                                    justifyContent: 'center', flexShrink: 0, transition: 'all 0.15s',
                                  }}>
                                    {checked && <FiCheck size={13} color="#fff" strokeWidth={3} />}
                                  </span>
                                  <input type="checkbox" checked={checked} onChange={() => toggleDish(dateKey, d.id)} style={{ display: 'none' }} />
                                  {d.imageUrl && <img src={d.imageUrl} alt="" style={{ width: 34, height: 34, borderRadius: 8, objectFit: 'cover' }} />}
                                  <div style={{ flex: 1, minWidth: 0 }}>
                                    <div style={{ fontSize: 13, fontWeight: 700, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{d.name}</div>
                                    <div style={{ fontSize: 11, color: 'var(--text-light)' }}>{fmt(d.price)}</div>
                                  </div>
                                </label>
                              );
                            })}
                          {dishes.filter((d) => d.isActive !== false && d.name.toLowerCase().includes(pickerSearch.toLowerCase())).length === 0 && (
                            <p style={{ color: 'var(--text-light)', fontSize: 13, textAlign: 'center', padding: 16 }}>Không tìm thấy món</p>
                          )}
                        </div>
                      </div>
                    )}
                  </div>
                </div>

                {/* Dish chips */}
                {dayDishIds.length > 0 ? (
                  <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
                    {dayDishIds.map((dishId) => {
                      const dish = getDish(dishId);
                      if (!dish) return null;
                      return (
                        <span key={dishId} style={{
                          display: 'inline-flex', alignItems: 'center', gap: 6, background: '#F0F4FF',
                          padding: '7px 14px', borderRadius: 24, fontSize: 13, fontWeight: 600, border: '1px solid #D6E4FF',
                          transition: 'all 0.15s',
                        }}>
                          {dish.imageUrl && <img src={dish.imageUrl} alt="" style={{ width: 22, height: 22, borderRadius: '50%', objectFit: 'cover' }} />}
                          <span style={{ fontWeight: 700 }}>{dish.name}</span>
                          <span style={{ color: 'var(--text-light)', fontSize: 11 }}>{fmt(dish.price)}</span>
                          <button onClick={() => removeDish(dateKey, dishId)} style={{
                            border: 'none', background: 'none', cursor: 'pointer', padding: 0, display: 'flex', marginLeft: 2,
                          }}><FiX size={14} color="var(--accent)" /></button>
                        </span>
                      );
                    })}
                  </div>
                ) : (
                  <div style={{ color: 'var(--text-light)', fontSize: 13, fontStyle: 'italic', paddingTop: 4 }}>
                    Chưa có món — nhấn "Thêm món" để bắt đầu
                  </div>
                )}
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
