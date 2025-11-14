import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class SubmitButton<T> extends ConsumerWidget {
  const SubmitButton({
    super.key,
    required this.provider,
    required this.form,
    required this.label,
    this.onSubmit,
    this.onSubmitWithoutForm,
    this.other = true,
  });

  final ProviderListenable<bool> provider;
  final AbstractControl<Object>? form;
  final String label;
  final void Function(Map<String, dynamic>)? onSubmit;
  final void Function()? onSubmitWithoutForm;
  final bool other;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(provider);
    return form != null
        ? _FilledButtonWithForm(
            form: form!,
            isLoading: isLoading,
            onSubmit: onSubmit,
            label: label,
            other: other,
          )
        : _FilledButtonWithOutForm(
            isLoading: isLoading,
            onSubmit: onSubmitWithoutForm,
            label: label,
            other: other,
          );
  }
}

class _FilledButtonWithForm extends StatelessWidget {
  const _FilledButtonWithForm({
    required this.form,
    required this.isLoading,
    required this.onSubmit,
    required this.label,
    required this.other,
  });

  final AbstractControl<Object> form;
  final bool isLoading;
  final void Function(Map<String, dynamic> p1)? onSubmit;
  final String label;
  final bool other;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: form.valid && !isLoading && other
          ? () {
              onSubmit?.call(form.value! as Map<String, dynamic>);
            }
          : null,
      child: isLoading ? const CircularProgressIndicator() : Text(label),
    );
  }
}

class _FilledButtonWithOutForm extends StatelessWidget {
  const _FilledButtonWithOutForm({
    required this.isLoading,
    required this.onSubmit,
    required this.label,
    required this.other,
  });

  final bool isLoading;
  final void Function()? onSubmit;
  final String label;
  final bool other;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: !isLoading && other ? onSubmit : null,
      child: isLoading ? const CircularProgressIndicator() : Text(label),
    );
  }
}
