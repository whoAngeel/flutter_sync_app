// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(storage)
const storageProvider = StorageProvider._();

final class StorageProvider extends $FunctionalProvider<HiveStorageService,
    HiveStorageService, HiveStorageService> with $Provider<HiveStorageService> {
  const StorageProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'storageProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$storageHash();

  @$internal
  @override
  $ProviderElement<HiveStorageService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HiveStorageService create(Ref ref) {
    return storage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HiveStorageService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HiveStorageService>(value),
    );
  }
}

String _$storageHash() => r'ee2276205c24517c10dc9c32a484f4f45013a537';

@ProviderFor(pendingFormsCount)
const pendingFormsCountProvider = PendingFormsCountProvider._();

final class PendingFormsCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  const PendingFormsCountProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'pendingFormsCountProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$pendingFormsCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return pendingFormsCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$pendingFormsCountHash() => r'fe7bf765f0167dbafce8e95321b587245654288b';

@ProviderFor(pendingForms)
const pendingFormsProvider = PendingFormsProvider._();

final class PendingFormsProvider extends $FunctionalProvider<
    List<FormDataModel>,
    List<FormDataModel>,
    List<FormDataModel>> with $Provider<List<FormDataModel>> {
  const PendingFormsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'pendingFormsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$pendingFormsHash();

  @$internal
  @override
  $ProviderElement<List<FormDataModel>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<FormDataModel> create(Ref ref) {
    return pendingForms(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<FormDataModel> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<FormDataModel>>(value),
    );
  }
}

String _$pendingFormsHash() => r'5f8c201d26f8a346c095073df53a4e952c85140a';

@ProviderFor(unsyncedForms)
const unsyncedFormsProvider = UnsyncedFormsProvider._();

final class UnsyncedFormsProvider extends $FunctionalProvider<
    List<FormDataModel>,
    List<FormDataModel>,
    List<FormDataModel>> with $Provider<List<FormDataModel>> {
  const UnsyncedFormsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'unsyncedFormsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$unsyncedFormsHash();

  @$internal
  @override
  $ProviderElement<List<FormDataModel>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<FormDataModel> create(Ref ref) {
    return unsyncedForms(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<FormDataModel> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<FormDataModel>>(value),
    );
  }
}

String _$unsyncedFormsHash() => r'8e19f249f5ebcfdbb39aa8e0a1b17df70be60ba8';
