import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@模型字典解析教学/MJModel.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@模型字典解析教学/game_model.dart';

// 作用：定义「模型字典解析教学」使用的 CategoryModel 数据字段及 JSON 转换。

class CategoryModel extends MJModel<CategoryModel> {
  int? categoryId;
  String? categoryName;
  List<GameModel>? games;

  CategoryModel({
    this.categoryId,
    this.categoryName,
    this.games,
  });

  @override
  Map<String, String> keyMapping() => {
    'categoryId': 'id',
    'categoryName': 'name',
    'games': 'game_list',
  };

  @override
  Map<String, dynamic> toJson() => {
    'id': categoryId,
    'name': categoryName,
    'game_list': games?.map((e) => e.toJson()).toList(),
  };

  @override
  List<String> getFieldNames() => ['categoryId', 'categoryName', 'games'];

  @override
  Type? getFieldType(String field) {
    switch (field) {
      case 'categoryId':
        return int;
      case 'categoryName':
        return String;
      case 'games':
        return GameModel;
    }
    return null;
  }

  @override
  void setField(String field, dynamic value) {
    switch (field) {
      case 'categoryId':
        categoryId = value;
        break;
      case 'categoryName':
        categoryName = value;
        break;
      case 'games':
        games = value?.cast<GameModel>();
        break;
    }
  }
}
