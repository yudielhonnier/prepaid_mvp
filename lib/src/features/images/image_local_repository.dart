import 'dart:io';

class ImageLocalRepository {
  ImageLocalRepository(this.rootDirectory);

  final Directory rootDirectory;
  Future<File?> getLocalImage(String imageName) async {
    final imageFile = File('${rootDirectory.path}/$imageName');
    if (await imageFile.exists()) {
      return imageFile;
    }
    return null;
  }

  Future<void> setLocalImage(String imageName, List<int> bytes) async {
    final imageFile =
        await File('${rootDirectory.path}/$imageName').create(recursive: true);
    await imageFile.writeAsBytes(bytes);
  }

  Future<void> clearAll() {
    return rootDirectory.delete(recursive: true);
  }
}
