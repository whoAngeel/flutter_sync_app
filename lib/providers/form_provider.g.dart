// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'form_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FormController)
const formControllerProvider = FormControllerProvider._();

final class FormControllerProvider
    extends $NotifierProvider<FormController, FormState> {
  const FormControllerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'formControllerProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$formControllerHash();

  @$internal
  @override
  FormController create() => FormController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FormState>(value),
    );
  }
}

String _$formControllerHash() => r'af2e52805ec3513afdf0a1fc89db51de5fee59f4';

abstract class _$FormController extends $Notifier<FormState> {
  FormState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<FormState, FormState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<FormState, FormState>, FormState, Object?, Object?>;
    element.handleValue(ref, created);
  }
}
