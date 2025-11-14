import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:prepaid/src/features/images/image_file_repository.dart';
import 'package:prepaid/src/features/images/image_local_repository.dart';
import 'package:prepaid/src/features/images/image_remote_repository.dart';
import 'package:prepaid/src/features/images/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dependencies.g.dart';

@Riverpod(keepAlive: true)
Future<Directory> imagesLocalDirectory(ImagesLocalDirectoryRef ref) async {
  final baseDir = await getApplicationSupportDirectory();
  return Directory('${baseDir.path}/images');
}

@Riverpod(keepAlive: true)
Future<ImageLocalRepository> imageLocalRepository(
  ImageLocalRepositoryRef ref,
) async {
  final directory = await ref.read(imagesLocalDirectoryProvider.future);
  return ImageLocalRepository(directory);
}

@Riverpod(keepAlive: true)
Future<ImageRemoteRepository> imageRemoteRepository(
  ImageRemoteRepositoryRef ref,
) async {
  return ImageRemoteRepository();
}

@Riverpod(keepAlive: true)
Future<ImageFileRepository> imageFileRepository(
  ImageFileRepositoryRef ref,
) async {
  final localRepository = await ref.read(imageLocalRepositoryProvider.future);
  final remoteRepository = await ref.read(imageRemoteRepositoryProvider.future);
  return ImageFileRepository(localRepository, remoteRepository);
}

@Riverpod(keepAlive: true)
Future<({ImageProvider<Object>? file, bool notAvailable})> getImage(
  GetImageRef ref,
  String imageName,
) async {
  if (kIsWeb) {
    return (
      file: NetworkImage(ImageUtils.nameToUrl(imageName)),
      notAvailable: false
    );
  }

  final repository = await ref.read(imageFileRepositoryProvider.future);
  final image = await repository.getImageFile(imageName);
  final notAvailable =
      await image?.stat().then((stat) => stat.size == kImageNotAvailableSize);

  return (
    file: image == null ? null : FileImage(image),
    notAvailable: notAvailable ?? true
  );
}

const kImageNotAvailableSize = 12062;
