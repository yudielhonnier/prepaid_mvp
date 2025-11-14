// ignore_for_file: unused_element

import 'dart:io';
import 'dart:typed_data';

import 'package:prepaid/src/features/images/image_local_repository.dart';
import 'package:prepaid/src/features/images/image_remote_repository.dart';
import 'package:prepaid/src/features/images/utils.dart';

class ImageFileRepository {
  ImageFileRepository(this.localRepository, this.remoteRepository);

  final ImageLocalRepository localRepository;
  final ImageRemoteRepository remoteRepository;

  /// Get the image from the local repository. If the image is not present in the local repository, it will be fetched from the remote repository and saved to the local repository.
  Future<File?> getImageFile(String imageName) async {
    final localImage = await localRepository.getLocalImage(imageName);
    if (localImage != null) {
      return localImage;
    }

    await _fetchAndSaveImage(imageName);
    return localRepository.getLocalImage(imageName);
  }

  /// Fetch the image from the remote repository and save it to the local repository.
  Future<Uint8List?> _fetchAndSaveImage(String imageName) async {
    final remoteImage =
        await remoteRepository.getImage(ImageUtils.nameToUrl(imageName));
    if (remoteImage != null) {
      await localRepository.setLocalImage(imageName, remoteImage);
    }
    return remoteImage;
  }

  Future<void> clearAll() {
    return localRepository.clearAll();
  }
}
