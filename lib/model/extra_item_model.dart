
class ExtraItem {
  String name;
  double price;
  bool isIncluded;

  ExtraItem({
    required this.name,
    required this.price,
    this.isIncluded = false,
  });
}