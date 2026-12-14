import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@模型字典解析教学/MJModel.dart';

// 作用：定义「模型字典解析教学」使用的 GameModel 数据字段及 JSON 转换。

class GameModel extends MJModel<GameModel> {
  int? id;
  String? name;
  bool? isOnline;

  GameModel({
    this.id,
    this.name,
    this.isOnline,
  });

  @override
  Map<String, String> keyMapping() => {
    'id': 'game_id',
    'name': 'game_name',
    'isOnline': 'online',
  };

  @override
  Map<String, dynamic> defaultValues() => {
    'isOnline': false,
  };

  @override
  Map<String, dynamic> toJson() => {
    'game_id': id,
    'game_name': name,
    'online': isOnline,
  };

  @override
  List<String> getFieldNames() => ['id', 'name', 'isOnline'];

  @override
  Type? getFieldType(String field) {
    switch (field) {
      case 'id':
        return int;
      case 'name':
        return String;
      case 'isOnline':
        return bool;
    }
    return null;
  }

  @override
  void setField(String field, dynamic value) {
    switch (field) {
      case 'id':
        id = value;
        break;
      case 'name':
        name = value;
        break;
      case 'isOnline':
        isOnline = value;
        break;
    }
  }
}
