import 'package:flutter/material.dart';

import 'supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  runApp(const KahrabaLinkApp());
}

const navy = Color(0xFF102544);
const blue = Color(0xFF1769AA);
const pale = Color(0xFFF3F7FB);

class KahrabaLinkApp extends StatelessWidget {
  const KahrabaLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'كهربا لينك',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pale,
        colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue),
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selected = 0;
  final pages = const [HomePage(), CatalogPage(), RequestPage(), AccountPage()];
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('كهربا لينك', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
            const SizedBox(width: 6),
          ],
        ),
        body: pages[selected],
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: (i) => setState(() => selected = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.category_outlined), selectedIcon: Icon(Icons.category), label: 'المنتجات'),
            NavigationDestination(icon: Icon(Icons.request_quote_outlined), selectedIcon: Icon(Icons.request_quote), label: 'طلب عرض'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [navy, blue]),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('كل احتياجات الكهرباء في مكان واحد', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('قارن عروض الموردين واطلب منتجاتك بسهولة.', style: TextStyle(color: Colors.white70)),
            SizedBox(height: 18),
            _SearchBox(),
          ]),
        ),
        const SizedBox(height: 22),
        const SectionTitle('تصفح الأقسام'),
        const SizedBox(height: 12),
        const Row(children: [
          Expanded(child: CategoryTile(icon: Icons.cable, title: 'كابلات')),
          SizedBox(width: 12),
          Expanded(child: CategoryTile(icon: Icons.lightbulb_outline, title: 'إضاءة')),
        ]),
        const SizedBox(height: 22),
        const SectionTitle('منتجات مميزة'),
        const SizedBox(height: 12),
        const ProductTile(name: 'كابل نحاس 4×16 مم', brand: 'مثال توضيحي • غير متاح للشراء', price: 'اطلب عرض سعر', icon: Icons.cable),
        const ProductTile(name: 'كشاف LED صناعي 150W', brand: 'مثال توضيحي • غير متاح للشراء', price: 'اطلب عرض سعر', icon: Icons.light),
        const SizedBox(height: 14),
        const Text('نسخة تجريبية: المنتجات والأسعار المعروضة بيانات توضيحية.', style: TextStyle(color: Colors.black54, fontSize: 12)),
      ],
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)),
    child: const TextField(
      decoration: InputDecoration(border: InputBorder.none, hintText: 'ابحث عن كابل أو منتج أو ماركة', prefixIcon: Icon(Icons.search)),
    ),
  );
}

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: const [
    SectionTitle('كتالوج المنتجات'),
    SizedBox(height: 8),
    Text('اختر القسم لاستعراض المنتجات المتاحة من الموردين المعتمدين.'),
    SizedBox(height: 14),
    CategoryTile(icon: Icons.cable, title: 'الكابلات والأسلاك'),
    SizedBox(height: 10),
    CategoryTile(icon: Icons.lightbulb_outline, title: 'الإضاءة'),
    SizedBox(height: 18),
    ProductTile(name: 'كابل نحاس 4×16 مم', brand: 'بيانات تجريبية', price: 'السعر حسب عرض المورد', icon: Icons.cable),
    ProductTile(name: 'كشاف LED صناعي 150W', brand: 'بيانات تجريبية', price: 'السعر حسب عرض المورد', icon: Icons.light),
  ]);
}

class RequestPage extends StatefulWidget {
  const RequestPage({super.key});
  @override
  State<RequestPage> createState() => _RequestPageState();
}
class _RequestPageState extends State<RequestPage> {
  final product = TextEditingController();
  final qty = TextEditingController();
  final details = TextEditingController();
  String category = 'كابلات';
  @override
  void dispose() { product.dispose(); qty.dispose(); details.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const SectionTitle('اطلب عرض سعر'),
    const SizedBox(height: 8),
    const Text('اكتب احتياجك وسيتمكن الموردون المعتمدون من تقديم عروضهم بعد ربط التطبيق بالنظام.'),
    const SizedBox(height: 18),
    DropdownButtonFormField<String>(
      value: category,
      decoration: const InputDecoration(labelText: 'القسم', border: OutlineInputBorder()),
      items: const [DropdownMenuItem(value: 'كابلات', child: Text('كابلات')), DropdownMenuItem(value: 'إضاءة', child: Text('إضاءة'))],
      onChanged: (v) => setState(() => category = v ?? 'كابلات'),
    ),
    const SizedBox(height: 12),
    TextField(controller: product, decoration: const InputDecoration(labelText: 'اسم المنتج / المواصفة', border: OutlineInputBorder())),
    const SizedBox(height: 12),
    TextField(controller: qty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية ووحدة القياس', border: OutlineInputBorder())),
    const SizedBox(height: 12),
    TextField(controller: details, maxLines: 4, decoration: const InputDecoration(labelText: 'تفاصيل إضافية', border: OutlineInputBorder())),
    const SizedBox(height: 16),
    FilledButton.icon(
      onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
        title: const Text('نموذج تجريبي'),
        content: const Text('تم اختبار واجهة الطلب فقط. إرسال الطلب فعلياً يحتاج ربط قاعدة البيانات وتسجيل الدخول.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً'))],
      )),
      icon: const Icon(Icons.send), label: const Text('إرسال طلب تجريبي'),
    ),
  ]);
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children:  [
    SectionTitle('حسابي'),
    SizedBox(height: 12),
    _AccountRow(
  icon: Icons.person,
  title: 'تسجيل الدخول / إنشاء حساب',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>  LoginPage(),
      ),
    );
  },
),
    _AccountRow(icon: Icons.business, title: 'تسجيل كمورد'),
    _AccountRow(icon: Icons.receipt_long, title: 'طلباتي وعروض الأسعار'),
    _AccountRow(icon: Icons.support_agent, title: 'الدعم والمساعدة'),
    SizedBox(height: 18),
    Text('بوابة الإدارة والمورد ستُفعّل بعد ربط الحسابات والصلاحيات.', style: TextStyle(color: Colors.black54)),
  ]);
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: navy));
}

class CategoryTile extends StatelessWidget {
  final IconData icon; final String title;
  const CategoryTile({required this.icon, required this.title, super.key});
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
      Icon(icon, size: 34, color: blue), const SizedBox(height: 8),
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    ])),
  );
}

class ProductTile extends StatelessWidget {
  final String name, brand, price; final IconData icon;
  const ProductTile({required this.name, required this.brand, required this.price, required this.icon, super.key});
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: CircleAvatar(backgroundColor: const Color(0xFFE4EFF9), child: Icon(icon, color: blue)),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('$brand\n$price'),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_left),
    ),
  );
}

class _AccountRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const _AccountRow({
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: Icon(icon, color: blue),
        title: Text(title),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }
}
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;
  bool isSignUp = false;

  Future<void> submit() async {
    setState(() => isLoading = true);

    try {
      if (isSignUp) {
        await Supabase.instance.client.auth.signUp(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
      } else {
        await Supabase.instance.client.auth.signInWithPassword(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSignUp
                ? 'تم إنشاء الحساب. تحقق من بريدك الإلكتروني إذا طُلب ذلك.'
                : 'تم تسجيل الدخول بنجاح',
          ),
        ),
      );

      if (!isSignUp) {
        Navigator.pop(context);
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> resetPassword() async {
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        emailController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال رابط استعادة كلمة المرور')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل الدخول'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.electrical_services, size: 65, color: blue),
              const SizedBox(height: 20),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : submit,
                  child: Text(
                    isLoading
                        ? 'جاري التنفيذ...'
                        : isSignUp
                            ? 'إنشاء حساب'
                            : 'دخول',
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() => isSignUp = !isSignUp);
                },
                child: Text(
                  isSignUp
                      ? 'لديك حساب؟ سجل الدخول'
                      : 'إنشاء حساب جديد',
                ),
              ),
              TextButton(
                onPressed: resetPassword,
                child: const Text('نسيت كلمة المرور؟'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
