// interface for local repository pattern for collections
abstract class LocalRepository<KeyType, T> {
  Future<void> save(T value);
  Future<void> saveMany(List<T> values);
  Future<T?> get(KeyType key);
  Future<List<T>> getMany({List<KeyType>? keys});
  Future<void> delete(KeyType key);
  Future<void> deleteMany({List<KeyType>? keys});
}

// interface for local repository pattern for singletons
abstract class LocalSingletonRepository<T> {
  Future<void> save(T value);
  Future<T?> get();
  Future<void> delete();
}
