import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

/// دیالوگ تایید حذف برای لیست‌ها و کارت‌ها
class DeleteConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmButtonText;
  final String cancelButtonText;
  final Function() onConfirm;
  final Function() onCancel;

  const DeleteConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onConfirm,
    required this.onCancel,
    this.confirmButtonText = "Delete",
    this.cancelButtonText = "Cancel",
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      title: _buildDialogTitle(),
      content: _buildDialogContent(),
      actions: [_buildDialogActions(context)],
    );
  }

  /// ساخت بخش عنوان دیالوگ
  Widget _buildDialogTitle() {
    return Column(
      children: [
        // آیکون هشدار
        Icon(
          Icons.warning_rounded,
          size: 48,
          color: Colors.orange[600],
        ),
        const SizedBox(height: 8),
        // عنوان دیالوگ
        MText(
          text: title,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// ساخت بخش محتوای دیالوگ
  Widget _buildDialogContent() {
    return MText(
      text: message,
      fontSize: 14,
      color: Colors.grey.shade700,
      textAlign: TextAlign.center,
    );
  }

  /// ساخت بخش دکمه‌های action
  Widget _buildDialogActions(BuildContext context) {
    return Row(
      children: [
        // دکمه لغو
        _buildCancelButton(context),
        const SizedBox(width: 12),
        // دکمه حذف
        _buildConfirmButton(context),
      ],
    );
  }

  /// ساخت دکمه لغو
  Widget _buildCancelButton(BuildContext context) {
    return Expanded(
      child: OutlinedButton(
        onPressed: () => _handleCancel(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.grey,
          side: BorderSide(color: Colors.grey[300]!),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: MText(
          text: cancelButtonText,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// ساخت دکمه تایید حذف
  Widget _buildConfirmButton(BuildContext context) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () => _handleConfirm(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: MText(
          text: confirmButtonText,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// مدیریت کلیک روی دکمه لغو
  void _handleCancel(BuildContext context) {
    onCancel();
    Navigator.of(context).pop();
  }

  /// مدیریت کلیک روی دکمه تایید
  void _handleConfirm(BuildContext context) {
    onConfirm();
    Navigator.of(context).pop();
  }
}