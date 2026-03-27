// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

part of 'translation_model.dart';

class TranslationEntryAdapter extends TypeAdapter<TranslationEntry> {
  @override
  final int typeId = 0;

  @override
  TranslationEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TranslationEntry(
      sourceText: fields[0] as String,
      translatedText: fields[1] as String,
      fromLang: fields[2] as String,
      toLang: fields[3] as String,
      createdAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, TranslationEntry obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.sourceText)
      ..writeByte(1)
      ..write(obj.translatedText)
      ..writeByte(2)
      ..write(obj.fromLang)
      ..writeByte(3)
      ..write(obj.toLang)
      ..writeByte(4)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TranslationEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
