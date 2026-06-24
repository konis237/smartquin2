import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class Input extends StatelessWidget {
  // placeholder
  final String placeholder;
  // background
  final Color background;
  // icon optionel
  final IconData? icon;
  // controller
  final TextEditingController? controller;
  // onChanged callback
  final void Function(String)? onChanged;

  const Input({
    super.key,
    this.icon,
    required this.placeholder,
    required this.background,
    this.controller,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ShadInput(
      controller: controller,
      onChanged: onChanged,
      decoration: ShadDecoration(
          color: background,
          secondaryBorder: ShadBorder.none,
          secondaryFocusedBorder: ShadBorder.all(
            color: AppColors.primary500,
            width: 2,
          )),
      cursorColor: AppColors.background,
      style: TextStyle(color: AppColors.background),
      leading: (icon != null)
          ? Icon(
              icon,
              color: AppColors.slate400,
            )
          : null,
      placeholder: Text(
        placeholder,
        style: TextStyle(color: AppColors.slate400),
      ),
    );
  }
}

class InputWithText extends StatelessWidget {
  // Texte du label
  final String text;

  // Placeholder
  final String placeholder;

  // Couleur de fond
  final Color background;

  // Icône optionnelle
  final IconData? icon;

  // Controller pour gerer le texte
  final TextEditingController? controller;

  // Validator pour la validation du formulaire
  final String? Function(String?)? validator;

  // Type de clavier
  final TextInputType? keyboardType;

  // Enabled/Disabled
  final bool enabled;

  // Callbacks
  final void Function(String)? onChanged;
  final void Function()? onEditingComplete;
  final void Function(String)? onSubmitted;

  const InputWithText({
    super.key,
    required this.text,
    required this.placeholder,
    required this.background,
    this.icon,
    this.controller,
    this.validator,
    this.keyboardType,
    this.enabled = true,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.slate700,
              ),
        ),

        const SizedBox(height: 8),

        // Input avec FormField pour validation
        FormField<String>(
          validator: validator,
          builder: (FormFieldState<String> field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShadInput(
                  controller: controller,
                  keyboardType: keyboardType,
                  enabled: enabled,
                  onChanged: (value) {
                    field.didChange(value);
                    onChanged?.call(value);
                  },
                  onEditingComplete: onEditingComplete,
                  onSubmitted: onSubmitted,
                  decoration: ShadDecoration(
                    color: background,
                    secondaryBorder: ShadBorder.none,
                    secondaryFocusedBorder: ShadBorder.all(
                      color: AppColors.primary500,
                      width: 2,
                    ),
                    errorBorder: field.hasError
                        ? ShadBorder.all(
                            color: Colors.red,
                            width: 2,
                          )
                        : ShadBorder.none,
                  ),
                  cursorColor: AppColors.slate400,
                  style: TextStyle(color: AppColors.slate700),
                  leading: (icon != null)
                      ? Icon(
                          icon,
                          color: AppColors.slate400,
                        )
                      : null,
                  placeholder: Text(
                    placeholder,
                    style: TextStyle(color: AppColors.slate400),
                  ),
                ),

                // Message d'erreur
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Text(
                      field.errorText!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),

        const SizedBox(height: 8),
      ],
    );
  }
}

// texte simple
class TextSimple extends StatelessWidget {
  final String text;
  const TextSimple({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.slate700,
          ),
    );
  }
}
