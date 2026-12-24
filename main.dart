import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const KolHagaApp());
}

const walletNumber = '01029030334';
const deposit = 50;
const shippingFee = 60;

class Product {
  final String name;
  final String category;
  final String image;
  final String desc;
  final double price;
  final double oldPrice;
  final double rating;
  const Product(this.name, this.category, this.image, this.desc,
      this.price, this.oldPrice, this.rating);
}

class Order {
  final Map<Product, int> items;
  final double total;
  final String customer;
  final String phone;
  final String address;
  int status = 0;
  bool cancelled = false;
  Order(this.items, this.total, this.customer, this.phone, this.address);
}

const products = [
  Product('سماعة بلوتوث برو', 'إلكترونيات', 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600', 'صوت نقي، عزل ضوضاء، بطارية 30 ساعة، ضمان سنة.', 449, 699, 4.8),
  Product('ساعة ذكية', 'إلكترونيات', 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600', 'قياس نبض ونوم، مكالمات بلوتوث، مقاومة للمياه.', 599, 1199, 4.6),
  Product('تيشيرت قطن', 'ملابس', 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600', 'قطن مصري 100%، مقاسات من M لحد XXL.', 199, 299, 4.5),
  Product('كوتشي رياضي', 'ملابس', 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600', 'نعل مريح للجري والمشي، مقاسات 40 لحد 45.', 649, 899, 4.7),
  Product('خلاط كهربائي', 'البيت', 'https://images.unsplash.com/photo-1570222094114-d054a817e56b?w=600', 'موتور 800 وات، دورق 1.5 لتر، مطحنة توابل.', 799, 1099, 4.4),
  Product('طقم حلل جرانيت', 'البيت', 'https://images.unsplash.com/photo-1584990347449-a2d4c2c044a9?w=600', '10 قطع غير لاصقة، توزيع حرارة متساوي.', 1499, 2100, 4.9),
  Product('عطر رجالي', 'الجمال', 'https://images.unsplash.com/photo-1541643600914-78b084683601?w=600', 'ثبات 12 ساعة، 100 مل، رائحة خشبية فاخرة.', 349, 499, 4.7),
  Product('كريم مرطب', 'الجمال', 'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=600', 'ترطيب عميق بالهيالورونيك، مناسب لكل أنواع البشرة.', 129, 180, 4.3),
];
final themeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);
class KolHagaApp extends StatelessWidget {
  const KolHagaApp({super.key});

  @override
  Widget build(BuildContext context) {
      return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(  
      debugShowCheckedModeBanner: false,
                theme: ThemeData.light().copyWith(
            scaffoldBackgroundColor: Colors.white,
          ),
          darkTheme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: const Color(0xFF000000),
          ),
          themeMode: mode,
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: SplashPage(),
      ),
    );      },
    );
  }
}
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>Directionality(
            textDirection: TextDirection.rtl,
              child: FirebaseAuth.instance.currentUser != null
                  ? const HomePage()
                  : const LoginPage(),
         ), 
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                'assets/logo.jpg',
                width: 170,
                height: 170,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'كل حاجة',
              style: TextStyle(
                color: Color(0xFF4B1D9E),
                fontSize: 42,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'كل اللي تحتاجه في مكان واحد',
              style: TextStyle(color: Color(0xFF4B1D9E), fontSize: 16),
            ),
            const SizedBox(height: 48),
            const SizedBox(
              width: 42,
              height: 42,
              child: CircularProgressIndicator(
                color: Colors.orange,
                strokeWidth: 4,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'جاري التحميل...',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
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
  final emailC = TextEditingController();
  final passC = TextEditingController();
  bool isNew = false;
  bool loading = false;
  String error = '';

  Future<void> submit() async {
    final email = emailC.text.trim();
    final pass = passC.text.trim();
    if (!email.contains('@') || pass.length < 6) {
      setState(() => error = 'اكتب جيميل صح وباسورد 6 حروف على الأقل');
      return;
    }
    setState(() { loading = true; error = ''; });
    try {
      if (isNew) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: pass);
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: pass);
      }
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
    } on FirebaseAuthException catch (e) {
      setState(() => error = e.code == 'email-already-in-use'
          ? 'الجيميل ده متسجل قبل كده، دوس دخول'
          : 'الجيميل أو الباسورد غلط');
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isNew ? 'إنشاء حساب' : 'تسجيل الدخول')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TextField(controller: emailC, keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'الجيميل', border: OutlineInputBorder())),
          const SizedBox(height: 14),
          TextField(controller: passC, obscureText: true,
              decoration: const InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder())),
          if (error.isNotEmpty) Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(error, style: const TextStyle(color: Colors.red))),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 50,
            child: ElevatedButton(onPressed: loading ? null : submit,
              child: Text(loading ? 'استنى...' : (isNew ? 'إنشاء حساب' : 'دخول')))),
          TextButton(
            onPressed: () => setState(() { isNew = !isNew; error = ''; }),
            child: Text(isNew ? 'عندي حساب، عايز أدخل' : 'معنديش حساب، عايز أسجل')),
          TextButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PhoneLoginPage())),
            child: const Text('الدخول برقم الفون'),
          ),
        ]),
      ),
    );
  }
}

class Loginpageold extends StatelessWidget {
  const Loginpageold({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const TextField(
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'رقم الموبايل أو الجيميل',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'كلمة السر',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HomePage(),
                    ),
                  );
                },
                child: const Text('دخول'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<Product, int> cart = {};
  final Set<Product> favorites = {};
  final List<Order> orders = [];
  String category = 'الكل';
  String search = '';
  int page = 0;
  final categories = ['الكل', 'إلكترونيات', 'ملابس', 'البيت', 'الجمال'];
  final statusNames = ['قيد التنفيذ', 'تم الشحن', 'في الطريق', 'تم التوصيل'];

  double get subtotal {
    var sum = 0.0;
    cart.forEach((p, q) {
      sum += p.price * q;
    });
    return sum;
  }

  double get total => cart.isEmpty ? 0 : subtotal + shippingFee;

  int get count {
    var sum = 0;
    cart.forEach((p, q) {
      sum += q;
    });
    return sum;
  }

  void add(Product p) {
    setState(() {
      cart[p] = (cart[p] ?? 0) + 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('اتضاف للسلة: ' + p.name)),
    );
  }

  void changeQty(Product p, int change) {
    setState(() {
      final q = (cart[p] ?? 0) + change;
      if (q <= 0) {
        cart.remove(p);
      } else {
        cart[p] = q;
      }
    });
  }

  void toggleFav(Product p) {
    setState(() {
      if (favorites.contains(p)) {
        favorites.remove(p);
      } else {
        favorites.add(p);
      }
    });
  }

  void openProduct(Product p) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              appBar: AppBar(title: Text(p.name)),
              body: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(
                      p.image,
                      height: 280,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) {
                        return const SizedBox(
                            height: 280, child: Icon(Icons.image, size: 80));
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name,
                              style: const TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  color: Colors.amber, size: 20),
                              Text(' ' + p.rating.toString()),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(p.desc, style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Text(p.price.toStringAsFixed(0) + ' جنيه',
                                  style: const TextStyle(
                                      color: Color(0xFFFF7A1A),
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(width: 10),
                              Text(p.oldPrice.toStringAsFixed(0) + ' جنيه',
                                  style: const TextStyle(
                                      decoration: TextDecoration.lineThrough,
                                      color: Colors.grey)),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                add(p);
                                Navigator.pop(context);
                              },
                              child: const Text('اضف للسلة'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void cancelOrder(Order order) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('إلغاء الطلب'),
          content:
              const Text('متأكد إنك عايز تلغي الطلب؟ العربون هيرجعلك على محفظتك.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('لا، خليه'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  order.cancelled = true;
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('أيوه، إلغي'),
            ),
          ],
        );
      },
    );
  }

  void support() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('خدمة العملاء'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('كلمنا واتساب أو اتصال على الرقم:'),
              SizedBox(height: 8),
              SelectableText(walletNumber,
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('يومياً من 10 صباحاً لحد 10 مساءً'),
              const SizedBox(height: 12),
ElevatedButton(
  onPressed: () async {
    final uri = Uri.parse('https://wa.me/201029030334');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  },
  child: const Text('فتح واتساب'),
),
            ],
          ),
        );
      },
    );
  }

  void checkout() {
    if (cart.isEmpty) return;
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('إتمام الطلب'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'الاسم'),
                ),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم الموبايل'),
                ),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'العنوان بالتفصيل'),
                ),
                const SizedBox(height: 16),
                Text('المنتجات: ' + subtotal.toStringAsFixed(0) + ' جنيه'),
                Text('الشحن: ' + shippingFee.toString() + ' جنيه'),
                Text('الإجمالي: ' + total.toStringAsFixed(0) + ' جنيه',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text(
                  '1- انسخ الرقم ده\n2- افتح فودافون كاش أو انستاباي وحول عربون الشحن 50 جنيه\n3- ارجع هنا ودوس حولت، أكد الطلب',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const SelectableText(
                  walletNumber,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('والباقي ' +
                    (total - deposit).toStringAsFixed(0) +
                    ' جنيه كاش عند الاستلام'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty ||
                    phoneController.text.isEmpty ||
                    addressController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('اكتب الاسم والموبايل والعنوان')),
                  );
                  return;
                }
                setState(() {
                  orders.add(Order(
                    Map.from(cart),
                    total,
                    nameController.text,
                    phoneController.text,
                    addressController.text,
                  ));
                  cart.clear();
                  page = 3;
                });
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم استلام طلبك بنجاح')),
                );
              },
              child: const Text('حولت، أكد الطلب'),
            ),
          ],
        );
      },
    );
  }

  Widget productCard(Product p) {
    final isFav = favorites.contains(p);
    return Card(
      color: const Color(0xFF211A33),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openProduct(p),
        child: Column(
          children: [
            Stack(
              children: [
                Image.network(
                  p.image,
                  height: 100,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) {
                    return const SizedBox(
                        height: 100, child: Icon(Icons.image, size: 48));
                  },
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.white,
                    ),
                    onPressed: () => toggleFav(p),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Text(p.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      Text(' ' + p.rating.toString()),
                    ],
                  ),
                  Text(p.price.toStringAsFixed(0) + ' جنيه',
                      style: const TextStyle(
                          color: Color(0xFFFF7A1A), fontSize: 18)),
                  Text(p.oldPrice.toStringAsFixed(0) + ' جنيه',
                      style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey)),
                  const SizedBox(height: 6),
                  ElevatedButton(
                    onPressed: () => add(p),
                    child: const Text('اضف للسلة'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget gridOf(List<Product> list) {
    if (list.isEmpty) {
      return const Center(child: Text('مفيش منتجات هنا'));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: list.length,
      itemBuilder: (context, i) => productCard(list[i]),
    );
  }

  Widget homeTab() {
    var shown = products.where((p) {
      final inCategory = category == 'الكل' || p.category == category;
      final inSearch = p.name.contains(search);
      return inCategory && inSearch;
    }).toList();

    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF8B5CF6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            'خصومات لحد 50%\nادفع عربون الشحن بس والباقي عند الاستلام',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'دور على منتج',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                search = value;
              });
            },
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            children: categories.map((c) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(c),
                  selected: category == c,
                  onSelected: (value) {
                    setState(() {
                      category = c;
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(child: gridOf(shown)),
      ],
    );
  }

  Widget cartTab() {
    if (cart.isEmpty) {
      return const Center(child: Text('السلة فاضية'));
    }
    final items = cart.keys.toList();
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final p = items[i];
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    p.image,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) {
                      return const Icon(Icons.image, size: 40);
                    },
                  ),
                ),
                title: Text(p.name),
                subtitle: Text(p.price.toStringAsFixed(0) + ' جنيه'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () => changeQty(p, -1),
                    ),
                    Text(cart[p].toString()),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => changeQty(p, 1),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text('المنتجات: ' + subtotal.toStringAsFixed(0) + ' جنيه'),
              Text('الشحن: ' + shippingFee.toString() + ' جنيه'),
              Text('الإجمالي: ' + total.toStringAsFixed(0) + ' جنيه',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: checkout,
                  child: const Text('إتمام الطلب'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget trackingBar(Order order) {
    return Row(
      children: List.generate(4, (i) {
        final done = i <= order.status;
        return Expanded(
          child: Column(
            children: [
              Icon(
                done ? Icons.check_circle : Icons.circle_outlined,
                color: done ? Colors.green : Colors.grey,
                size: 22,
              ),
              Text(
                statusNames[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: done ? Colors.green : Colors.grey,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget ordersTab() {
    if (orders.isEmpty) {
      return const Center(child: Text('لسه معملتش أي طلب'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      itemBuilder: (context, i) {
        final order = orders[i];
        final names = order.items.entries.map((e) {
          return e.key.name + ' x' + e.value.toString();
        }).join('\n');
        return Card(
          color: const Color(0xFF211A33),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('طلب رقم ' + (i + 1).toString() + ' - ' + order.customer,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(names),
                Text(order.phone),
                Text(order.address),
                Text('الإجمالي: ' + order.total.toStringAsFixed(0) + ' جنيه'),
                const SizedBox(height: 12),
                if (order.cancelled)
                  const Text('الطلب ملغي',
                      style: TextStyle(
                          color: Colors.red, fontWeight: FontWeight.bold))
                else ...[
                  trackingBar(order),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (order.status < 3)
                        TextButton(
                          onPressed: () {
                            setState(() {
                              order.status++;
                            });
                          },
                          child: const Text('تحديث الحالة (تجربة)'),
                        ),
                      const Spacer(),
                      if (order.status == 0)
                        TextButton(
                          onPressed: () => cancelOrder(order),
                          child: const Text('إلغاء الطلب',
                              style: TextStyle(color: Colors.red)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
Widget profileTab() {
  final user = FirebaseAuth.instance.currentUser;

  Future<void> pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 60,
      maxWidth: 400,
    );
    if (picked == null || user == null) return;
    try {
      final bytes = await picked.readAsBytes();
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({'photoBase64': base64Encode(bytes), 'email': user.email, 'phone': user.phoneNumber},
              SetOptions(merge: true));
      await user.reload();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('حصل خطأ: $e')));
      }
    }
  }

  return ListView(
    padding: const EdgeInsets.all(24),
    children: [
      StreamBuilder<DocumentSnapshot>(
  stream: user == null ? null : FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
  builder: (context, snap) {
    final data = snap.data?.data() as Map<String, dynamic>?;
    final photo = data?['photoBase64'] as String?;
    return GestureDetector(
      onTap: pickPhoto,
      child: CircleAvatar(
        radius: 40,
        backgroundImage: photo != null ? MemoryImage(base64Decode(photo)) : null,
        child: photo == null ? const Icon(Icons.add_a_photo, size: 40) : null,
      ),
    );
  },
),
      const SizedBox(height: 16),
      Text(
        user?.displayName ?? user?.email ?? user?.phoneNumber ?? 'مستخدم',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      if (user?.email != null)
        Text(user!.email!, textAlign: TextAlign.center),
      if (user?.phoneNumber != null)
        Text(user!.phoneNumber!, textAlign: TextAlign.center),
      const SizedBox(height: 24),
      ElevatedButton.icon(
        onPressed: () async {
          await FirebaseAuth.instance.signOut();
          if (!mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => PhoneLoginPage()),
            (r) => false,
          );
        },
        icon: const Icon(Icons.logout),
        label: const Text('تسجيل الخروج'),
      ),
    ],
  );
}
  @override
  Widget build(BuildContext context) {
    final titles = ['كل حاجة', 'المفضلة', 'السلة', 'طلباتي', 'حسابي'];
    final tabs = [
      homeTab(),
      gridOf(favorites.toList()),
      cartTab(),
      ordersTab(),
      profileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[page]),
        actions: [
                    ValueListenableBuilder<ThemeMode>(
              valueListenable: themeNotifier,
              builder: (context, mode, _) => IconButton(
                icon: Icon(mode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () => themeNotifier.value =
                    mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
              ),
            ),  IconButton(
            icon: const Icon(Icons.support_agent),
            onPressed: support,
          ),
        ],
      ),
      body: tabs[page],
      bottomNavigationBar: NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (value) {
          setState(() {
            page = value;
          });
        },
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
          const NavigationDestination(
              icon: Icon(Icons.favorite), label: 'المفضلة'),
          NavigationDestination(
            icon: Badge(
              label: Text(count.toString()),
              child: const Icon(Icons.shopping_cart),
            ),
            label: 'السلة',
          ),
          const NavigationDestination(
              icon: Icon(Icons.receipt_long), label: 'طلباتي'),
          NavigationDestination(icon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }
}
class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});
  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false;
  bool isLogin = true;

  Future<void> submit() async {
    setState(() => loading = true);
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailCtrl.text.trim(),
          password: passCtrl.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailCtrl.text.trim(),
          password: passCtrl.text.trim(),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'حصل خطأ')),
        );
      }
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'الإيميل',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'الباسورد',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : submit,
              child: Text(loading
                  ? 'استنى...'
                  : isLogin
                      ? 'دخول'
                      : 'إنشاء حساب'),
            ),
            TextButton(
              onPressed: () => setState(() => isLogin = !isLogin),
              child: Text(isLogin
                  ? 'معندكش حساب؟ اعمل حساب'
                  : 'عندك حساب؟ ادخل'),
            ),
          ],
        ),
      ),
    );
  }
}
  
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('الملف الشخصي')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
  onTap: () async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked == null) return;

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final ref = FirebaseStorage.instance
        .ref()
        .child('profile_images/$uid.jpg');

    await ref.putFile(File(picked.path));
    final url = await ref.getDownloadURL();

    await FirebaseAuth.instance.currentUser!
        .updatePhotoURL(url);
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set({'photoURL': url}, SetOptions(merge: true));

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث الصورة')),
      );
    }
  },
  child: Stack(
    children: [
      CircleAvatar(
        radius: 50,
        backgroundImage: user?.photoURL != null
            ? NetworkImage(user!.photoURL!)
            : null,
        child: user?.photoURL == null
            ? const Icon(Icons.person, size: 50)
            : null,
      ),
      const Positioned(
        bottom: 0,
        right: 0,
        child: CircleAvatar(
          radius: 16,
          child: Icon(Icons.camera_alt, size: 16),
        ),
      ),
    ],
  ),
),
            const SizedBox(height: 16),
            Text(user?.displayName ?? 'عميلنا العزيز',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (user?.email != null) Text(user!.email!),
            if (user?.phoneNumber != null) Text(user!.phoneNumber!),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      ),
    );
  }
}
