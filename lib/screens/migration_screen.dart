import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/firestore_migration_service.dart';
import '../app/advanced_theme.dart';

/// 🔄 Migration Screen
/// Admin screen to run Firestore migration

class MigrationScreen extends StatefulWidget {
  const MigrationScreen({super.key});

  @override
  State<MigrationScreen> createState() => _MigrationScreenState();
}

class _MigrationScreenState extends State<MigrationScreen> {
  final _migrationService = FirestoreMigrationService();
  bool _isRunning = false;
  String _status = 'جاهز';
  int _successCount = 0;
  int _skipCount = 0;
  int _errorCount = 0;

  Future<void> _createTestAccounts() async {
    setState(() {
      _isRunning = true;
      _status = 'جارٍ إنشاء الحسابات التجريبية...';
    });

    try {
      await _migrationService.createTestAccounts();
      
      setState(() {
        _status = 'تم إنشاء الحسابات بنجاح!';
        _isRunning = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم إنشاء الحسابات التجريبية:\nadmin@dary.app / 123456\nagent@dary.app / 123456\nuser@dary.app / 123456'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _status = 'خطأ: $e';
        _isRunning = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ في إنشاء الحسابات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _seedAgencies({bool overwrite = false}) async {
    setState(() {
      _isRunning = true;
      _status = 'جارٍ إضافة الشركات العقارية...';
    });

    try {
      await _migrationService.seedAgencies(overwrite: overwrite);
      
      setState(() {
        _status = 'تم إضافة الشركات بنجاح!';
        _isRunning = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم إضافة الشركات العقارية بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _status = 'خطأ: $e';
        _isRunning = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ في إضافة الشركات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _seedCompounds({bool overwrite = false}) async {
    setState(() {
      _isRunning = true;
      _status = 'جارٍ إضافة المجمعات السكنية...';
    });

    try {
      await _migrationService.seedCompounds(overwrite: overwrite);

      setState(() {
        _status = 'تم إضافة المجمعات بنجاح!';
        _isRunning = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم إضافة المجمعات السكنية بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _status = 'خطأ: $e';
        _isRunning = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ في إضافة المجمعات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _runMigration({bool overwrite = false}) async {
    setState(() {
      _isRunning = true;
      _status = 'جارٍ النقل...';
      _successCount = 0;
      _skipCount = 0;
      _errorCount = 0;
    });

    try {
      await _migrationService.runFullMigration(overwrite: overwrite);
      
      setState(() {
        _status = 'تم النقل بنجاح!';
        _isRunning = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم نقل البيانات بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _status = 'خطأ: $e';
        _isRunning = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ في النقل: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('نقل البيانات إلى Firestore'),
        backgroundColor: DarYAdvancedColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(DarYSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(DarYSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'حالة النقل',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: DarYSpacing.md),
                    Text(
                      _status,
                      style: TextStyle(
                        fontSize: 16,
                        color: _isRunning ? DarYAdvancedColors.primary : DarYAdvancedColors.textDark,
                      ),
                    ),
                    if (_isRunning) ...[
                      const SizedBox(height: DarYSpacing.md),
                      const LinearProgressIndicator(),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: DarYSpacing.lg),
            ElevatedButton.icon(
              onPressed: _isRunning ? null : () => _runMigration(overwrite: false),
              icon: const Icon(Icons.cloud_upload),
              label: const Text('بدء النقل (بدون استبدال)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: DarYAdvancedColors.primary,
                padding: const EdgeInsets.all(DarYSpacing.md),
              ),
            ),
            const SizedBox(height: DarYSpacing.md),
            OutlinedButton.icon(
              onPressed: _isRunning ? null : () => _runMigration(overwrite: true),
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة النقل (استبدال البيانات)'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(DarYSpacing.md),
              ),
            ),
            const SizedBox(height: DarYSpacing.md),
            OutlinedButton.icon(
              onPressed: _isRunning ? null : _createTestAccounts,
              icon: const Icon(Icons.person_add),
              label: const Text('إنشاء الحسابات التجريبية'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(DarYSpacing.md),
                foregroundColor: DarYAdvancedColors.success,
              ),
            ),
            const SizedBox(height: DarYSpacing.md),
            OutlinedButton.icon(
              onPressed: _isRunning ? null : () => _seedAgencies(overwrite: false),
              icon: const Icon(Icons.business),
              label: const Text('إضافة الشركات العقارية'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(DarYSpacing.md),
                foregroundColor: DarYAdvancedColors.info,
              ),
            ),
            const SizedBox(height: DarYSpacing.md),
            OutlinedButton.icon(
              onPressed: _isRunning ? null : () => _seedCompounds(overwrite: false),
              icon: const Icon(Icons.apartment),
              label: const Text('إضافة المجمعات السكنية'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(DarYSpacing.md),
                foregroundColor: DarYAdvancedColors.accent,
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('العودة للصفحة الرئيسية'),
            ),
          ],
        ),
      ),
    );
  }
}
