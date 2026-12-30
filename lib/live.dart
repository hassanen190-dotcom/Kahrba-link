import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient get db => Supabase.instance.client;

void toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

/// Loads a list once and shows loading / error / empty states.
class Loader extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> Function() load;
  final Widget Function(List<Map<String, dynamic>>) builder;
  final String empty;
  const Loader({super.key, required this.load, required this.builder, required this.empty});
  @override
  State<Loader> createState() => _LoaderState();
}

class _LoaderState extends State<Loader> {
  late Future<List<Map<String, dynamic>>> future = widget.load();
  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: TextButton(
                onPressed: () => setState(() { future = widget.load(); }),
                child: const Text('تعذر التحميل. اضغط للمحاولة مرة أخرى'),
              ),
            );
          }
          if (snap.data!.isEmpty) return Center(child: Text(widget.empty));
          return widget.builder(snap.data!);
        },
      );
}

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});
  @override
  Widget build(BuildContext context) => Loader(
        load: () => db.from('categories').select('id, name').eq('active', true).order('name'),
        empty: 'لا توجد أقسام بعد',
        builder: (rows) => ListView(padding: const EdgeInsets.all(16), children: [
          for (final c in rows)
            Card(
              child: ListTile(
                title: Text(c['name']),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => Directionality(
                    textDirection: TextDirection.rtl,
                    child: ProductsPage(id: c['id'], name: c['name']),
                  ),
                )),
              ),
            ),
        ]),
      );
}

class ProductsPage extends StatefulWidget {
  final String id, name;
  const ProductsPage({super.key, required this.id, required this.name});
  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

String brandOf(Map p) => p['catalog_brands']?['name'] ?? 'بدون ماركة';

String? metalOf(Map p) {
  final n = p['name'] as String;
  if (n.contains('نحاس')) return 'نحاس';
  if (n.contains('ألومنيوم')) return 'ألومنيوم';
  return null;
}

String? coresOf(Map p) {
  final n = p['name'] as String;
  if (n.startsWith('سلك')) return 'Single core';
  final m = RegExp(r'(\d+)×[\d.]+(\+)?').firstMatch(n);
  if (m == null) return null;
  if (m[2] != null) return '${m[1]}.5 core';
  return m[1] == '2' ? 'Double core' : '${m[1]} core';
}

String? typeOf(Map p) {
  final n = p['name'] as String;
  for (final t in ['مسلح', 'ترمو', 'مجدول', 'شعر']) {
    if (n.contains(t)) return t;
  }
  return n.startsWith('سلك') ? 'سلك مصمت' : null;
}

class _ProductsPageState extends State<ProductsPage> {
  static const filters = <String, String? Function(Map)>{
    'الماركة': brandOf,
    'المعدن': metalOf,
    'عدد القلوب': coresOf,
    'النوع': typeOf,
  };
  final Map<String, String?> chosen = {};
  String search = '';

  // Supabase returns at most 1000 rows per request, so load in pages.
  Future<List<Map<String, dynamic>>> load() async {
    final all = <Map<String, dynamic>>[];
    while (true) {
      final rows = await db.from('catalog_products')
          .select('name, unit, catalog_brands(name)')
          .eq('category_id', widget.id).eq('is_active', true)
          .order('sku')
          .range(all.length, all.length + 999);
      all.addAll(rows);
      if (rows.length < 1000) return all;
    }
  }

  bool matches(Map p, [String? skip]) => filters.entries.every((f) =>
      f.key == skip || chosen[f.key] == null || f.value(p) == chosen[f.key]);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.name)),
        body: Loader(
          load: load,
          empty: 'لا توجد منتجات في هذا القسم بعد',
          builder: (rows) {
            final q = search.trim().replaceAll(RegExp('[*xX]'), '×');
            final shown = rows.where((p) => matches(p) && (p['name'] as String).contains(q)).toList();
            return Column(children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(children: [
                  TextField(
                    decoration: const InputDecoration(hintText: 'ابحث بالمقاس، مثال 4×16', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
                    onChanged: (v) => setState(() => search = v),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      for (final f in filters.entries)
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: DropdownButton<String?>(
                            value: chosen[f.key],
                            hint: Text(f.key),
                            items: [
                              DropdownMenuItem<String?>(value: null, child: Text('${f.key}: الكل')),
                              for (final o in {
                                ...rows.where((p) => matches(p, f.key)).map(f.value).whereType<String>(),
                                if (chosen[f.key] != null) chosen[f.key]!,
                              })
                                DropdownMenuItem<String?>(value: o, child: Text(o)),
                            ],
                            onChanged: (v) => setState(() => chosen[f.key] = v),
                          ),
                        ),
                    ]),
                  ),
                  Text('${shown.length} صنف'),
                ]),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: shown.length,
                  itemBuilder: (_, i) => Card(
                    child: ListTile(
                      title: Text(shown[i]['name']),
                      subtitle: Text('${brandOf(shown[i])} • ${shown[i]['unit']}'),
                    ),
                  ),
                ),
              ),
            ]);
          },
        ),
      );
}

class RequestPage extends StatefulWidget {
  const RequestPage({super.key});
  @override
  State<RequestPage> createState() => _RequestPageState();
}

class _RequestPageState extends State<RequestPage> {
  final product = TextEditingController();
  final qty = TextEditingController();
  final unit = TextEditingController(text: 'قطعة');
  final details = TextEditingController();
  List<Map<String, dynamic>> categories = [];
  String? category;
  bool sending = false;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    try {
      final rows = await db.from('categories').select('id, name').eq('active', true).order('name');
      if (mounted) setState(() => categories = rows);
    } catch (_) {
      if (mounted) toast(context, 'تعذر تحميل الأقسام');
    }
  }

  @override
  void dispose() {
    for (final c in [product, qty, unit, details]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> send() async {
    final user = db.auth.currentUser;
    final amount = num.tryParse(qty.text.trim());
    if (user == null) return toast(context, 'سجل الدخول من صفحة حسابي أولاً');
    if (product.text.trim().isEmpty || unit.text.trim().isEmpty || amount == null || amount <= 0) {
      return toast(context, 'اكتب المنتج والكمية (أرقام إنجليزية) والوحدة');
    }
    setState(() => sending = true);
    try {
      await db.from('rfqs').insert({
        'customer_id': user.id,
        'category_id': category,
        'product_description': product.text.trim(),
        'quantity': amount,
        'unit': unit.text.trim(),
        'details': details.text.trim(),
      });
      product.clear();
      qty.clear();
      details.clear();
      if (mounted) toast(context, 'تم إرسال طلبك');
    } catch (_) {
      if (mounted) toast(context, 'تعذر إرسال الطلب، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Widget field(TextEditingController c, String label, {TextInputType? type, int lines = 1}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: type,
          maxLines: lines,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
          value: category,
          decoration: const InputDecoration(labelText: 'القسم', border: OutlineInputBorder()),
          items: [for (final c in categories) DropdownMenuItem(value: c['id'] as String, child: Text(c['name']))],
          onChanged: (v) => setState(() => category = v),
        ),
        const SizedBox(height: 12),
        field(product, 'اسم المنتج / المواصفة'),
        field(qty, 'الكمية', type: TextInputType.number),
        field(unit, 'الوحدة (قطعة، متر، لفة)'),
        field(details, 'تفاصيل إضافية', lines: 4),
        FilledButton(onPressed: sending ? null : send, child: Text(sending ? 'جاري الإرسال...' : 'إرسال الطلب')),
      ]);
}

class MyRequestsPage extends StatelessWidget {
  const MyRequestsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('طلباتي وعروض الأسعار')),
        body: Loader(
          load: () => db.from('rfqs')
              .select('product_description, quantity, unit, quotations(price, notes)')
              .eq('customer_id', db.auth.currentUser!.id)
              .order('created_at', ascending: false),
          empty: 'لا توجد طلبات بعد',
          builder: (rows) => ListView(padding: const EdgeInsets.all(16), children: [
            for (final r in rows)
              Card(
                child: ExpansionTile(
                  title: Text(r['product_description']),
                  subtitle: Text('${r['quantity']} ${r['unit']} • عروض: ${(r['quotations'] as List).length}'),
                  children: [
                    for (final q in r['quotations'] as List)
                      ListTile(title: Text('${q['price']} جنيه'), subtitle: Text(q['notes'] ?? '')),
                  ],
                ),
              ),
          ]),
        ),
      );
}
