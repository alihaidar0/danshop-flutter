import 'package:inspireui/utils/logs.dart';

class Brands {
  dynamic id;
  String? name;
  String? thumbnail;

  Brands(this.id, this.name, this.thumbnail);

  Brands.empty(this.id)
      : name = '',
        thumbnail = '';

  Brands.fromJson(Map<String, dynamic> parsedJson) {
    try {
      id = parsedJson['id'].toString();
      name = parsedJson['name'];
      thumbnail = parsedJson['thumbnail'];
    } catch (e, trace) {
      printLog(trace);
      printLog('Brand $name error: ${e.toString()}');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'thumbnail': thumbnail,
    };
  }

  @override
  String toString() => 'Brand {id: $id, name: $name}';
}
