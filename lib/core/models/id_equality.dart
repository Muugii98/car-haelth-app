/// `id`-гаар тэнцүү эсэхийг тодорхойлно: серверээс дахин татсан ижил бичлэг
/// (`list.contains`, `list.remove`, сонголт харьцуулах) зөв ажиллана.
mixin IdEquality {
  int get id;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType && (other as IdEquality).id == id;

  @override
  int get hashCode => Object.hash(runtimeType, id);
}
