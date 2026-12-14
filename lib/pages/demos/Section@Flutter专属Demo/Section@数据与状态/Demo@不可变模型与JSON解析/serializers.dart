library serializers; // ✅ 加上这一句非常关键！

import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@不可变模型与JSON解析/video_item.dart';
import 'package:built_collection/built_collection.dart'; // ✅ 没有这一句就会找不到 BuiltList

part 'serializers.g.dart'; // ✅ 生成器才能识别到它，并生成对应的序列化文件

// 作用：注册 built_value 示例模型的序列化器，统一 JSON 与不可变对象的转换。

@SerializersFor([VideoItem, VideoList])
final Serializers serializers =
    (_$serializers.toBuilder()
          ..addPlugin(StandardJsonPlugin())
          ..addBuilderFactory(
            const FullType(
              BuiltList,
              [FullType(VideoItem)],
            ),
            () => ListBuilder<VideoItem>(),
          ))
        .build();
