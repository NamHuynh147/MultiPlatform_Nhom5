import 'package:flutter/material.dart';
import 'package:trek_bikes_app/bike.dart';
import 'package:trek_bikes_app/bike_repository.dart';
import 'package:trek_bikes_app/category.dart';
import 'package:trek_bikes_app/category_repository.dart';
import 'package:trek_bikes_app/session_helper.dart';
import 'package:trek_bikes_app/sub_category.dart';
import 'package:trek_bikes_app/sub_category_repository.dart';

class HomePage extends StatefulWidget {
  final String title;
  const HomePage({super.key, required this.title});

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _memberId;
  String? _role;
  String? _email;
  int? _categoryId;
  Set<int> _selected = {};
  List<Category> _categories = [];
  List<SubCategory> _subCategories = [];
  List<Bike> _bikes = [];

  Future<void> _loadBikes() async {
    List<Bike> data;
    if (_selected.isEmpty) {
      if (_categoryId != null) {
        data = await BikeRepository.getBikesByCategory(_categoryId!);
      } else {
        data = await BikeRepository.getBikes();
      }
    } else {
      data = await BikeRepository.getBikesBySubCategories(_selected.toList());
    }
    setState(() {
      _bikes = data;
    });
  }

  Future<void> _loadCategories() async {
    var data = await CategoryRepository.getCategories();
    setState(() {
      _categories = data;
    });
  }

  Future<void> _loadSubCategories() async {
    List<SubCategory> data = _categoryId == null
        ? await SubCategoryRepository.getSubCategories()
        : await SubCategoryRepository.getSubCategoriesByCategory(_categoryId!);
    setState(() {
      _subCategories = data;
    });
  }

  Future<void> _loadData() async {
    String? mid = await SessionHelper.memberId;
    String? role = await SessionHelper.role;
    String? email = await SessionHelper.email;
    if (mid != null && role != null) {
      setState(() {
        _memberId = mid;
        _role = role;
        _email = email;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadCategories();
    _loadSubCategories();
    _loadBikes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Image.asset('assets/trek.png', width: 64),
        title: Wrap(
          spacing: 8,
          children: _categories.map((p) {
            return FilterChip(
              label: Text(p.name),
              avatar: Image.asset('assets/categories/${p.icon}'),
              selected: _categoryId != null && _categoryId == p.id,
              onSelected: (bool val) {
                setState(() {
                  if (val) {
                    _categoryId = p.id;
                  } else {
                    _categoryId = null;
                  }
                  _selected.clear();
                });
                _loadSubCategories();
                _loadBikes();
              },
            );
          }).toList(),
        ),
      ),
      body: Column(
        children: [
          Wrap(
            children: _subCategories.map((p) {
              return FilterChip(
                label: Text(p.name),
                avatar: Image.asset(
                  'assets/subcategories/${p.imageUrl}',
                  width: 64,
                ),
                selected: _selected.contains(p.id),
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      _selected.add(p.id);
                    } else {
                      _selected.remove(p.id);
                    }
                  });
                  _loadBikes();
                },
              );
            }).toList(),
          ),
          Expanded(
            child: GridView.builder(
              itemCount: _bikes.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
              ),
              itemBuilder: (context, index) {
                //
                Bike item = _bikes[index];
                return Column(
                  children: [
                    Text(item.name),
                    Image.asset('assets/bikes/${item.imageUrl}', width: 256),
                    Text('Price: ${item.price}'),
                    ElevatedButton.icon(
                      onPressed: () => _onDetails(item.id),
                      label: Text('Details'),
                      icon: Icon(Icons.details),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      endDrawer: Drawer(
        child: Column(
          children: [
            if (_memberId == null) ...[
              ElevatedButton.icon(
                onPressed: _onLogin,
                label: const Text('Login'),
                icon: const Icon(Icons.login),
              ),
              ElevatedButton.icon(
                onPressed: _onRegister,
                label: const Text('Register'),
                icon: const Icon(Icons.person),
              ),
            ] else ...[
              ElevatedButton.icon(
                onPressed: _onProfile,
                label: const Text('Profile'),
                icon: const Icon(Icons.details),
              ),
              ElevatedButton.icon(
                onPressed: _onLogout,
                label: const Text('Logout'),
                icon: const Icon(Icons.logout),
              ),
              ElevatedButton.icon(
                onPressed: _onMember,
                label: const Text('Member'),
                icon: const Icon(Icons.person),
              ),
              ElevatedButton.icon(
                onPressed: _onCart,
                label: Text('Cart'),
                icon: Icon(Icons.shopping_cart),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _onCart() async {
    await Navigator.pushNamed(context, '/cart');
  }

  void _onDetails(int id) async {
    await Navigator.pushNamed(context, '/details', arguments: id);
  }

  void _onLogin() async {
    var result = await Navigator.pushNamed(context, '/login');
    if (result == true) {
      await _loadData();
    }
  }

  void _onRegister() async {
    await Navigator.pushNamed(context, '/register');
  }

  void _onProfile() async {
    await Navigator.pushNamed(context, '/profile');
  }

  void _onLogout() async {
    await SessionHelper.delete();
    setState(() {
      _memberId = null;
      _role = null;
      _email = null;
    });
    await _loadData();
  }

  void _onMember() async {
    await Navigator.pushNamed(context, '/member');
  }
}
