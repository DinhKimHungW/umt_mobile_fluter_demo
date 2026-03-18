class Dish {
  final String id;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final bool isActive;

  Dish({required this.id, required this.name, this.description, required this.price, this.imageUrl, this.isActive = true});

  factory Dish.fromJson(Map<String, dynamic> json) {
    return Dish(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'],
      isActive: json['isActive'] ?? true,
    );
  }
}

class MenuDay {
  final String id;
  final DateTime date;
  final List<MenuDayDish> dishes;

  MenuDay({required this.id, required this.date, this.dishes = const []});

  factory MenuDay.fromJson(Map<String, dynamic> json) {
    return MenuDay(
      id: json['id'],
      date: DateTime.parse(json['date']),
      dishes: json['dishes'] != null
          ? (json['dishes'] as List).map((d) => MenuDayDish.fromJson(d)).toList()
          : [],
    );
  }
}

class MenuDayDish {
  final String id;
  final String dishId;
  final bool isSoldOut;
  final Dish? dish;

  MenuDayDish({required this.id, required this.dishId, this.isSoldOut = false, this.dish});

  factory MenuDayDish.fromJson(Map<String, dynamic> json) {
    return MenuDayDish(
      id: json['id'],
      dishId: json['dishId'] ?? json['dish_id'],
      isSoldOut: json['isSoldOut'] ?? json['is_sold_out'] ?? false,
      dish: json['dish'] != null ? Dish.fromJson(json['dish']) : null,
    );
  }
}

class PickupSlot {
  final String id;
  final String startTime;
  final String endTime;
  final int maxCapacity;

  PickupSlot({required this.id, required this.startTime, required this.endTime, required this.maxCapacity});

  factory PickupSlot.fromJson(Map<String, dynamic> json) {
    return PickupSlot(
      id: json['id'],
      startTime: json['startTime'] ?? json['start_time'],
      endTime: json['endTime'] ?? json['end_time'],
      maxCapacity: json['maxCapacity'] ?? json['max_capacity'],
    );
  }

  String get label => '$startTime - $endTime';
}
