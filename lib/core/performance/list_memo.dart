/// Mémoisation légère pour éviter de recalculer des listes filtrées.
class ListMemo<T> {
  Object? _inputKey;
  T? _value;

  T get(Object inputKey, T Function() compute) {
    if (_inputKey == inputKey && _value != null) {
      return _value as T;
    }
    _inputKey = inputKey;
    return _value = compute();
  }

  void invalidate() {
    _inputKey = null;
    _value = null;
  }
}

Object memoKey(Object? a, [Object? b, Object? c, Object? d]) {
  return Object.hash(a, b, c, d);
}

bool sameArtisanLists(List<dynamic> a, List<dynamic> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i].id != b[i].id) return false;
  }
  return true;
}
