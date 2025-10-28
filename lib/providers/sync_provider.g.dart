// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sync)
const syncProvider = SyncProvider._();

final class SyncProvider
    extends $FunctionalProvider<SyncService, SyncService, SyncService>
    with $Provider<SyncService> {
  const SyncProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'syncProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$syncHash();

  @$internal
  @override
  $ProviderElement<SyncService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncService create(Ref ref) {
    return sync(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncService>(value),
    );
  }
}

String _$syncHash() => r'5a74607e500ae99c2e34241f58f32ba2c7fb1e84';

@ProviderFor(ConnectivityStatus)
const connectivityStatusProvider = ConnectivityStatusProvider._();

final class ConnectivityStatusProvider
    extends $AsyncNotifierProvider<ConnectivityStatus, bool> {
  const ConnectivityStatusProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'connectivityStatusProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$connectivityStatusHash();

  @$internal
  @override
  ConnectivityStatus create() => ConnectivityStatus();
}

String _$connectivityStatusHash() =>
    r'014891b699328dd5dbd18d3c71f4191caf383976';

abstract class _$ConnectivityStatus extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<bool>, bool>,
        AsyncValue<bool>,
        Object?,
        Object?>;
    element.handleValue(ref, created);
  }
}

@ProviderFor(SyncProgress)
const syncProgressProvider = SyncProgressProvider._();

final class SyncProgressProvider
    extends $NotifierProvider<SyncProgress, double?> {
  const SyncProgressProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'syncProgressProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$syncProgressHash();

  @$internal
  @override
  SyncProgress create() => SyncProgress();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double?>(value),
    );
  }
}

String _$syncProgressHash() => r'aa5573f278626b0c072a0777629d6ee025e94d2b';

abstract class _$SyncProgress extends $Notifier<double?> {
  double? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<double?, double?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<double?, double?>, double?, Object?, Object?>;
    element.handleValue(ref, created);
  }
}

@ProviderFor(FormSynchronizer)
const formSynchronizerProvider = FormSynchronizerProvider._();

final class FormSynchronizerProvider
    extends $AsyncNotifierProvider<FormSynchronizer, SyncResult?> {
  const FormSynchronizerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'formSynchronizerProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$formSynchronizerHash();

  @$internal
  @override
  FormSynchronizer create() => FormSynchronizer();
}

String _$formSynchronizerHash() => r'9adf659b83d1dca5102035a8e7ff21b91a010d55';

abstract class _$FormSynchronizer extends $AsyncNotifier<SyncResult?> {
  FutureOr<SyncResult?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<SyncResult?>, SyncResult?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<SyncResult?>, SyncResult?>,
        AsyncValue<SyncResult?>,
        Object?,
        Object?>;
    element.handleValue(ref, created);
  }
}
