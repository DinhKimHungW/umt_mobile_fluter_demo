import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'admin_utils.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final _searchCtrl = TextEditingController();
  bool _loading = true;
  List<dynamic> _products = [];
  List<dynamic> _categories = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService.get(ApiConstants.adminProducts),
        ApiService.get(ApiConstants.adminCategories),
      ]);
      if (!mounted) return;
      setState(() {
        _products = asList(results[0]['data']);
        _categories = asList(results[1]['data']);
      });
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<JsonMap> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _products.map(asMap).where((item) {
      if (q.isEmpty) return true;
      return (item['name']?.toString().toLowerCase() ?? '').contains(q);
    }).toList();
  }

  String _categoryName(JsonMap product) {
    final category = asMap(product['category']);
    if (category['name'] != null) return category['name'].toString();
    final categoryId = product['categoryId']?.toString();
    final match =
        _categories.map(asMap).where((c) => c['id'] == categoryId).firstOrNull;
    return match?['name']?.toString() ?? '-';
  }

  int _totalStock(JsonMap product) {
    return asList(product['variants'])
        .fold<int>(0, (sum, v) => sum + intValue(asMap(v)['stockQuantity']));
  }

  DateTime? _nearestExpiry(JsonMap product) {
    final dates = <DateTime>[];
    for (final variant in asList(product['variants'])) {
      for (final batch in asList(asMap(variant)['stockBatches'])) {
        final b = asMap(batch);
        if (intValue(b['quantity']) <= 0 || b['expiryDate'] == null) continue;
        final date = DateTime.tryParse(b['expiryDate'].toString());
        if (date != null) dates.add(date);
      }
    }
    if (dates.isEmpty) return null;
    dates.sort();
    return dates.first;
  }

  Future<void> _openProductForm([JsonMap? product]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _ProductFormSheet(
          product: product, categories: _categories.map(asMap).toList()),
    );
    if (saved == true) {
      if (mounted) {
        showAdminSnack(context,
            product == null ? 'Đã tạo sản phẩm' : 'Đã cập nhật sản phẩm');
      }
      await _load();
    }
  }

  Future<void> _openRestock(JsonMap product) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _RestockSheet(product: product),
    );
    if (saved == true) {
      if (mounted) showAdminSnack(context, 'Đã nhập thêm hàng');
      await _load();
    }
  }

  Future<void> _delete(JsonMap product) async {
    final ok = await confirmAction(
      context,
      title: 'Xoá sản phẩm?',
      message: 'Xoá sản phẩm "${product['name']}"?',
      confirmText: 'Xoá',
    );
    if (!ok) return;
    try {
      await ApiService.delete(
          ApiConstants.adminProduct(product['id'].toString()));
      if (mounted) showAdminSnack(context, 'Đã xoá sản phẩm');
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openProductForm(),
        icon: const Icon(Icons.add),
        label: const Text('Thêm'),
      ),
      body: Column(
        children: [
          AdminSearchField(
            controller: _searchCtrl,
            hintText: 'Tìm sản phẩm...',
            onChanged: (_) => setState(() {}),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const AdminEmptyState(message: 'Không có sản phẩm')
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final product = filtered[index];
                            final stock = _totalStock(product);
                            final expiry = _nearestExpiry(product);
                            final expired = expiry != null &&
                                expiry.isBefore(DateTime.now());
                            return BorderedCard(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ProductImage(
                                          imageUrl:
                                              product['imageUrl']?.toString(),
                                          width: 74,
                                          height: 74),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            BoldItalicText(
                                                product['name']?.toString() ??
                                                    'Sản phẩm',
                                                fontSize: 15,
                                                maxLines: 2),
                                            const SizedBox(height: 3),
                                            Text(_categoryName(product),
                                                style: const TextStyle(
                                                    color: AppColors.textLight,
                                                    fontSize: 12)),
                                            const SizedBox(height: 5),
                                            BoldItalicText(
                                                money(product['basePrice']),
                                                fontSize: 14,
                                                color: AppColors.accent),
                                          ],
                                        ),
                                      ),
                                      StatusBadge(
                                        text: stock > 0
                                            ? '$stock tồn'
                                            : 'Hết hàng',
                                        color: stock > 0
                                            ? AppColors.success
                                            : AppColors.accent,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      StatusBadge(
                                        text:
                                            '${asList(product['variants']).length} biến thể',
                                        color: AppColors.secondary,
                                      ),
                                      if (expiry != null)
                                        StatusBadge(
                                          text: expired
                                              ? 'HSD: hết hạn'
                                              : 'HSD: ${displayDate(expiry)}',
                                          color: expired
                                              ? AppColors.accent
                                              : AppColors.success,
                                        )
                                      else
                                        const StatusBadge(
                                            text: 'Không HSD',
                                            color: AppColors.textLight),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () => _openRestock(product),
                                        icon: const Icon(Icons.add_box_outlined,
                                            color: Colors.orange),
                                        label: const Text('Nhập hàng'),
                                      ),
                                      TextButton.icon(
                                        onPressed: () =>
                                            _openProductForm(product),
                                        icon: const Icon(Icons.edit_outlined),
                                        label: const Text('Sửa'),
                                      ),
                                      TextButton.icon(
                                        onPressed: () => _delete(product),
                                        icon: const Icon(Icons.delete_outline,
                                            color: AppColors.accent),
                                        label: const Text('Xoá',
                                            style: TextStyle(
                                                color: AppColors.accent)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _VariantDraft {
  final TextEditingController sizeCtrl;
  final TextEditingController colorCtrl;
  final TextEditingController priceCtrl;
  final TextEditingController stockCtrl;

  _VariantDraft({
    String size = '',
    String color = '',
    dynamic priceModifier = 0,
    dynamic stockQuantity = 0,
  })  : sizeCtrl = TextEditingController(text: size),
        colorCtrl = TextEditingController(text: color),
        priceCtrl =
            TextEditingController(text: priceModifier?.toString() ?? '0'),
        stockCtrl =
            TextEditingController(text: stockQuantity?.toString() ?? '0');

  JsonMap toJson() => {
        if (sizeCtrl.text.trim().isNotEmpty) 'size': sizeCtrl.text.trim(),
        if (colorCtrl.text.trim().isNotEmpty) 'color': colorCtrl.text.trim(),
        'priceModifier': doubleValue(priceCtrl.text),
        'stockQuantity': intValue(stockCtrl.text),
      };

  void dispose() {
    sizeCtrl.dispose();
    colorCtrl.dispose();
    priceCtrl.dispose();
    stockCtrl.dispose();
  }
}

class _ProductFormSheet extends StatefulWidget {
  final JsonMap? product;
  final List<JsonMap> categories;

  const _ProductFormSheet({required this.product, required this.categories});

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _stockCtrl = TextEditingController(text: '0');
  final _expiryCtrl = TextEditingController();
  final _variants = <_VariantDraft>[];
  String? _categoryId;
  bool _hasExpiry = false;
  bool _saving = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _categoryId = product?['categoryId']?.toString() ??
        (widget.categories.isNotEmpty
            ? widget.categories.first['id']?.toString()
            : null);
    if (product != null) {
      _nameCtrl.text = product['name']?.toString() ?? '';
      _priceCtrl.text = product['basePrice']?.toString() ?? '';
      _imageCtrl.text = product['imageUrl']?.toString() ?? '';
      _descCtrl.text = product['description']?.toString() ?? '';
      final variants = asList(product['variants']).map(asMap).toList();
      final isDefault = variants.length <= 1 &&
          variants.every((v) =>
              (v['size'] == null || v['size'].toString().isEmpty) &&
              (v['color'] == null || v['color'].toString().isEmpty));
      if (isDefault) {
        _stockCtrl.text = variants.isNotEmpty
            ? intValue(variants.first['stockQuantity']).toString()
            : '0';
      } else {
        for (final v in variants) {
          _variants.add(_VariantDraft(
            size: v['size']?.toString() ?? '',
            color: v['color']?.toString() ?? '',
            priceModifier: v['priceModifier'] ?? 0,
            stockQuantity: v['stockQuantity'] ?? 0,
          ));
        }
      }
      for (final v in variants) {
        for (final batch in asList(v['stockBatches'])) {
          final exp = asMap(batch)['expiryDate'];
          if (exp != null) {
            _hasExpiry = true;
            _expiryCtrl.text = apiDate(DateTime.parse(exp.toString()));
            return;
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _imageCtrl.dispose();
    _descCtrl.dispose();
    _stockCtrl.dispose();
    _expiryCtrl.dispose();
    for (final variant in _variants) {
      variant.dispose();
    }
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final initial = DateTime.tryParse(_expiryCtrl.text) ??
        DateTime.now().add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _expiryCtrl.text = apiDate(picked));
  }

  void _addVariant() => setState(() => _variants.add(_VariantDraft()));

  void _removeVariant(int index) {
    final item = _variants.removeAt(index);
    item.dispose();
    setState(() {});
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _categoryId == null ||
        doubleValue(_priceCtrl.text) < 0) {
      showAdminSnack(context, 'Vui lòng nhập tên, danh mục và giá hợp lệ',
          success: false);
      return;
    }

    setState(() => _saving = true);
    final body = <String, dynamic>{
      'categoryId': _categoryId,
      'name': _nameCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'basePrice': doubleValue(_priceCtrl.text),
      if (_imageCtrl.text.trim().isNotEmpty) 'imageUrl': _imageCtrl.text.trim(),
      'expiryDate': _hasExpiry && _expiryCtrl.text.trim().isNotEmpty
          ? _expiryCtrl.text.trim()
          : null,
      if (_variants.isEmpty) 'stockQuantity': intValue(_stockCtrl.text),
      if (_variants.isNotEmpty)
        'variants': _variants.map((v) => v.toJson()).toList(),
    };

    try {
      if (_isEdit) {
        await ApiService.put(
            ApiConstants.adminProduct(widget.product!['id'].toString()),
            body: body);
      } else {
        await ApiService.post(ApiConstants.adminProducts, body: body);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BoldItalicText(_isEdit ? 'Cập nhật sản phẩm' : 'Thêm sản phẩm',
                fontSize: 20),
            const SizedBox(height: 16),
            TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Tên sản phẩm')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              decoration: const InputDecoration(labelText: 'Danh mục'),
              items: widget.categories
                  .map((c) => DropdownMenuItem<String>(
                      value: c['id']?.toString(),
                      child: Text(c['name']?.toString() ?? 'Danh mục')))
                  .toList(),
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Giá gốc'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _imageCtrl,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'URL ảnh, nhiều ảnh cách nhau bằng dấu phẩy'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descCtrl,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Mô tả'),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              value: _hasExpiry,
              onChanged: (v) => setState(() {
                _hasExpiry = v;
                if (!v) _expiryCtrl.clear();
              }),
              contentPadding: EdgeInsets.zero,
              title: const Text('Sản phẩm có hạn sử dụng'),
              activeThumbColor: AppColors.success,
            ),
            if (_hasExpiry) ...[
              TextField(
                controller: _expiryCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Hạn sử dụng',
                  suffixIcon: IconButton(
                      icon: const Icon(Icons.event), onPressed: _pickExpiry),
                ),
                onTap: _pickExpiry,
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                const BoldItalicText('Biến thể', fontSize: 16),
                const Spacer(),
                TextButton.icon(
                    onPressed: _addVariant,
                    icon: const Icon(Icons.add),
                    label: const Text('Thêm')),
              ],
            ),
            if (_variants.isEmpty)
              TextField(
                controller: _stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Tồn kho'),
              )
            else
              ...List.generate(_variants.length, (index) {
                final variant = _variants[index];
                return BorderedCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  borderWidth: 1,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          BoldItalicText('Biến thể ${index + 1}', fontSize: 14),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: AppColors.accent),
                            onPressed: () => _removeVariant(index),
                          ),
                        ],
                      ),
                      TextField(
                          controller: variant.sizeCtrl,
                          decoration: const InputDecoration(labelText: 'Size')),
                      const SizedBox(height: 10),
                      TextField(
                          controller: variant.colorCtrl,
                          decoration: const InputDecoration(labelText: 'Màu')),
                      const SizedBox(height: 10),
                      TextField(
                        controller: variant.priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: '+/- Giá'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: variant.stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Tồn kho'),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                    child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Huỷ'))),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Đang lưu...' : 'Lưu'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RestockSheet extends StatefulWidget {
  final JsonMap product;

  const _RestockSheet({required this.product});

  @override
  State<_RestockSheet> createState() => _RestockSheetState();
}

class _RestockSheetState extends State<_RestockSheet> {
  final _quantityCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  String? _variantId;
  bool _hasExpiry = false;
  bool _saving = false;

  List<JsonMap> get _variants =>
      asList(widget.product['variants']).map(asMap).toList();

  @override
  void initState() {
    super.initState();
    if (_variants.isNotEmpty) _variantId = _variants.first['id']?.toString();
  }

  @override
  void dispose() {
    _quantityCtrl.dispose();
    _expiryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _expiryCtrl.text = apiDate(picked));
  }

  Future<void> _save() async {
    final qty = intValue(_quantityCtrl.text);
    if (_variantId == null || qty <= 0) {
      showAdminSnack(context, 'Vui lòng chọn biến thể và số lượng > 0',
          success: false);
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiService.post(
          ApiConstants.adminProductRestock(widget.product['id'].toString()),
          body: {
            'variantId': _variantId,
            'quantity': qty,
            'expiryDate': _hasExpiry && _expiryCtrl.text.isNotEmpty
                ? _expiryCtrl.text
                : null,
          });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected =
        _variants.where((v) => v['id']?.toString() == _variantId).firstOrNull;
    final batches =
        selected == null ? <dynamic>[] : asList(selected['stockBatches']);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BoldItalicText('Nhập thêm hàng', fontSize: 20),
            Text(widget.product['name']?.toString() ?? '',
                style: const TextStyle(color: AppColors.textLight)),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _variantId,
              decoration: const InputDecoration(labelText: 'Biến thể'),
              items: _variants.map((v) {
                final label = [v['size'], v['color']]
                    .where((e) => e != null && e.toString().isNotEmpty)
                    .join(' / ');
                return DropdownMenuItem(
                  value: v['id']?.toString(),
                  child: Text(
                      '${label.isEmpty ? "Mặc định" : label} • Kho: ${intValue(v['stockQuantity'])}'),
                );
              }).toList(),
              onChanged: (v) => setState(() => _variantId = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _quantityCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Số lượng nhập thêm'),
            ),
            SwitchListTile(
              value: _hasExpiry,
              onChanged: (v) => setState(() {
                _hasExpiry = v;
                if (!v) _expiryCtrl.clear();
              }),
              contentPadding: EdgeInsets.zero,
              title: const Text('Lô hàng có hạn sử dụng'),
              activeThumbColor: AppColors.success,
            ),
            if (_hasExpiry)
              TextField(
                controller: _expiryCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Hạn sử dụng',
                  suffixIcon: IconButton(
                      icon: const Icon(Icons.event), onPressed: _pickExpiry),
                ),
                onTap: _pickExpiry,
              ),
            if (batches.isNotEmpty) ...[
              const AdminSectionHeader(title: 'Lô hiện tại'),
              ...batches.map((batch) {
                final b = asMap(batch);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text('SL: ${intValue(b['quantity'])}'),
                  subtitle: Text(b['expiryDate'] == null
                      ? 'Không HSD'
                      : 'HSD: ${displayDate(b['expiryDate'])}'),
                );
              }),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                    child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Huỷ'))),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Đang nhập...' : 'Nhập hàng'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
