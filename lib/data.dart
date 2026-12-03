import 'package:flutter/material.dart';

/// An item that can be borrowed (lend listing) or bought (sell listing).
class Item {
  Item({
    required this.id,
    required this.title,
    required this.category,
    required this.condition,
    required this.price,
    required this.forSale,
    required this.ownerName,
    required this.km,
    required this.location,
    required this.description,
    required this.from,
    required this.to,
    this.image,
    this.ownerAvatar,
    this.rating = 0,
    this.reviews = 0,
    this.mine = false,
  });

  final String id;
  final String title;
  final String category;
  final String condition;
  final double price; // per day if lend, full price if for sale
  final bool forSale;
  final String ownerName;
  final String? ownerAvatar;
  final double km;
  final String location;
  final String description;
  final DateTime from;
  final DateTime to;
  final String? image;
  final double rating;
  final int reviews;
  final bool mine;

  String get priceLabel =>
      forSale ? '\$${price.toStringAsFixed(0)}' : '\$${price.toStringAsFixed(0)}/day';
}

/// A borrow / lend / buy / sell transaction shown in "My items".
class Txn {
  Txn({
    required this.item,
    required this.type,
    required this.status,
    required this.start,
    required this.end,
    required this.total,
    this.otherUser,
  });

  final Item item;
  final String type; // Borrowed, Lent, Bought, Sold
  String status; // Requested, Active, Due, Returned, Paid
  final DateTime start;
  final DateTime end;
  final double total;
  final String? otherUser;
  bool rated = false;
}

class Message {
  Message(this.text, this.me, this.time);
  final String text;
  final bool me;
  final DateTime time;
}

const categories = ['Tools', 'Electronics', 'Books', 'Sports', 'Furniture', 'Camping'];
const categoryIcons = <String, IconData>{
  'Tools': Icons.handyman_outlined,
  'Electronics': Icons.photo_camera_outlined,
  'Books': Icons.menu_book_outlined,
  'Sports': Icons.pedal_bike_outlined,
  'Furniture': Icons.chair_outlined,
  'Camping': Icons.forest_outlined,
};
const conditions = ['New', 'Like New', 'Good', 'Used'];
const sampleImages = [
  'assets/images/drill.jpg',
  'assets/images/tent.jpg',
  'assets/images/bike.jpg',
  'assets/images/camera.jpg',
  'assets/images/lamp.jpg',
  'assets/images/books.jpg',
];

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
String fmtDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';
String fmtDay(DateTime d) => '${_days[d.weekday - 1]}, ${fmtDate(d)}';
String fmtTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour < 12 ? 'AM' : 'PM'}';
}

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

/// Simple in-memory app state (no backend). Screens listen to it with ListenableBuilder.
class AppState extends ChangeNotifier {
  AppState() {
    _seed();
  }

  // ---- user ----
  String userName = 'Rabbi Hasan';
  String userLocation = 'Maple Neighborhood';
  String userEmail = 'rabbi@borrowmate.app';
  double userRating = 4.9;
  int userReviews = 18;
  int baseLent = 12;
  int baseBorrowed = 9;

  // ---- navigation ----
  int tab = 0;
  void goTab(int i) {
    tab = i;
    notifyListeners();
  }

  // ---- search filters ----
  String query = '';
  int searchMode = 2; // 0 Buy, 1 Sell, 2 Borrow, 3 Lend
  String category = 'All';
  double? maxKm = 3;
  String conditionFilter = 'Any';
  double? maxPrice;

  void setCategoryAndSearch(String c) {
    category = c;
    maxKm = null;
    tab = 1;
    notifyListeners();
  }

  void resetFilters() {
    query = '';
    category = 'All';
    maxKm = null;
    conditionFilter = 'Any';
    maxPrice = null;
    notifyListeners();
  }

  void update() => notifyListeners();

  // ---- data ----
  final List<Item> items = [];
  final List<Txn> txns = [];
  final Map<String, List<Message>> chats = {};
  final Map<String, String?> chatAvatars = {};
  final Map<String, Item?> chatItems = {};

  List<Item> get nearby => items.where((i) => !i.mine).toList();
  List<Item> get myListings => items.where((i) => i.mine).toList();

  List<Item> get searchResults {
    final q = query.trim().toLowerCase();
    return items.where((i) {
      final mineMode = searchMode == 1 || searchMode == 3;
      if (i.mine != mineMode) return false;
      final wantSale = searchMode == 0 || searchMode == 1;
      if (i.forSale != wantSale) return false;
      if (q.isNotEmpty &&
          !i.title.toLowerCase().contains(q) &&
          !i.category.toLowerCase().contains(q) &&
          !i.description.toLowerCase().contains(q)) {
        return false;
      }
      if (category != 'All' && i.category != category) return false;
      if (!i.mine && maxKm != null && i.km > maxKm!) return false;
      if (conditionFilter != 'Any' && i.condition != conditionFilter) return false;
      if (maxPrice != null && i.price > maxPrice!) return false;
      return true;
    }).toList();
  }

  int get itemsLent => baseLent + txns.where((t) => t.type == 'Lent').length - 1;
  int get itemsBorrowed =>
      baseBorrowed + txns.where((t) => t.type == 'Borrowed').length - 4;

  void addItem(Item item) {
    items.insert(0, item);
    notifyListeners();
  }

  void addTxn(Txn t) {
    txns.insert(0, t);
    notifyListeners();
  }

  void confirmReturn(Txn t) {
    t.status = 'Returned';
    notifyListeners();
  }

  void rate(Txn t) {
    t.rated = true;
    notifyListeners();
  }

  void sendMessage(String owner, String text) {
    final list = chats.putIfAbsent(owner, () => []);
    list.add(Message(text, true, DateTime.now()));
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 1200), () {
      final first = owner.split(' ').first;
      list.add(Message(_autoReply(text, first), false, DateTime.now()));
      notifyListeners();
    });
  }

  String _autoReply(String text, String name) {
    final t = text.toLowerCase();
    if (t.contains('available') || t.contains('borrow')) {
      return 'Yes, it\'s available! Send me a borrow request in the app 😊';
    }
    if (t.contains('pick') || t.contains('time')) {
      return 'Pickup works for me. See you then!';
    }
    if (t.contains('thank')) return 'You\'re welcome!';
    return 'Sounds good, thanks for the message!';
  }

  void openChat(String owner, String? avatar, Item? item) {
    chats.putIfAbsent(owner, () => []);
    chatAvatars[owner] = avatar;
    if (item != null) chatItems[owner] = item;
  }

  void _seed() {
    final d = _today();
    Item mk(String id, String title, String cat, String cond, double price, bool sale,
        String owner, String? avatar, double km, String loc, String desc, String? img,
        double rating, int reviews) {
      return Item(
        id: id,
        title: title,
        category: cat,
        condition: cond,
        price: price,
        forSale: sale,
        ownerName: owner,
        ownerAvatar: avatar,
        km: km,
        location: loc,
        description: desc,
        image: img,
        rating: rating,
        reviews: reviews,
        from: d,
        to: d.add(const Duration(days: 16)),
      );
    }

    final drill = mk('1', 'Cordless Drill', 'Tools', 'Like New', 10, false, 'Maya Chen',
        'assets/images/maya.jpg', 0.6, 'Maple Street',
        '18V cordless drill. Includes 2 batteries & charger.', 'assets/images/drill.jpg', 4.9, 24);
    final lamp = mk('2', 'Oak Desk Lamp', 'Furniture', 'Good', 28, true, 'Jordan Lee', null, 1.1,
        'Cedar Road', 'Warm light oak desk lamp, LED bulb included.', 'assets/images/lamp.jpg', 4.7, 11);
    final tent = mk('3', '4-Person Tent', 'Camping', 'Good', 15, false, 'Maya Chen',
        'assets/images/maya.jpg', 1.8, 'Maple Street', 'Waterproof 4-person dome tent with pegs and bag.',
        'assets/images/tent.jpg', 4.9, 24);
    final books = mk('4', 'Design Books', 'Books', 'Used', 18, true, 'Sam Patel', null, 2.3,
        'Elm Avenue', 'Set of 3 popular books in good reading condition.', 'assets/images/books.jpg', 4.6, 8);
    final bike = mk('5', 'Commuter Bike', 'Sports', 'Good', 18, false, 'Samira Patel', null, 1.3,
        'Oak Lane', 'Light city bike with lock and helmet.', 'assets/images/bike.jpg', 4.8, 15);
    final camera = mk('6', 'Mirrorless Camera', 'Electronics', 'Like New', 22, false, 'Alex Rivera',
        null, 2.4, 'Pine Street', 'Mirrorless camera with 2 lenses and memory card.',
        'assets/images/camera.jpg', 5.0, 30);
    items.addAll([drill, lamp, tent, books, bike, camera]);

    final chairs = Item(
      id: '7',
      title: 'Camping Chairs (x2)',
      category: 'Camping',
      condition: 'Good',
      price: 6,
      forSale: false,
      ownerName: userName,
      km: 0,
      location: userLocation,
      description: 'Two folding camping chairs.',
      from: d,
      to: d.add(const Duration(days: 30)),
      mine: true,
    );
    items.add(chairs);

    txns.addAll([
      Txn(item: tent, type: 'Borrowed', status: 'Due', start: d.subtract(const Duration(days: 3)),
          end: d.add(const Duration(days: 2)), total: 75, otherUser: 'Maya Chen'),
      Txn(item: drill, type: 'Borrowed', status: 'Active', start: d, end: d.add(const Duration(days: 3)),
          total: 55, otherUser: 'Maya Chen'),
      Txn(item: camera, type: 'Borrowed', status: 'Requested', start: d.add(const Duration(days: 5)),
          end: d.add(const Duration(days: 7)), total: 66, otherUser: 'Alex Rivera'),
      Txn(item: bike, type: 'Borrowed', status: 'Returned', start: d.subtract(const Duration(days: 10)),
          end: d.subtract(const Duration(days: 8)), total: 36, otherUser: 'Samira Patel')
        ..rated = true,
      Txn(item: chairs, type: 'Lent', status: 'Active', start: d, end: d.add(const Duration(days: 4)),
          total: 24, otherUser: 'Tom Nguyen'),
      Txn(item: books, type: 'Bought', status: 'Paid', start: d.subtract(const Duration(days: 4)),
          end: d.subtract(const Duration(days: 4)), total: 18, otherUser: 'Sam Patel'),
    ]);

    final now = DateTime.now();
    chats['Maya Chen'] = [
      Message('Hi Maya! Is the cordless drill available this Friday to Monday?', true,
          now.subtract(const Duration(minutes: 40))),
      Message('Hey Rabbi! Yes, both batteries are charged and ready for you.', false,
          now.subtract(const Duration(minutes: 35))),
      Message('Awesome, I can pick it up around 10 AM near Maple & 4th.', true,
          now.subtract(const Duration(minutes: 30))),
    ];
    chatAvatars['Maya Chen'] = 'assets/images/maya.jpg';
    chatItems['Maya Chen'] = drill;
  }
}

final app = AppState();
