// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/opportunity_model.dart';
import '../../models/application_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/application_provider.dart';
import '../../widgets/shared_widgets.dart';

class ApplyScreen extends StatefulWidget {
  final OpportunityModel opportunity;
  const ApplyScreen({super.key, required this.opportunity});

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _availabilityCtrl = TextEditingController();

  String? _resumeFileName;
  String? _coverLetterFileName;
  bool _submitted = false;
  int _currentStep = 0;

  // Total steps is now 2 (0-indexed: 0 and 1)
  static const int _totalSteps = 2;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _nameCtrl.text = auth.user?.displayName ?? '';
    _emailCtrl.text = auth.user?.email ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _availabilityCtrl.dispose();
    super.dispose();
  }

  // ── Date range picker ────────────────────────────────────────────────────
  Future<void> _pickAvailability() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      initialDateRange: DateTimeRange(
        start: now,
        end: now.add(const Duration(days: 90)),
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.aluNavy,
              onPrimary: Colors.white,
              secondary: AppColors.aluRed,
              onSecondary: Colors.white,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.aluNavy,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (range != null) {
      final start =
          '${range.start.day}/${range.start.month}/${range.start.year}';
      final end = '${range.end.day}/${range.end.month}/${range.end.year}';
      setState(() {
        _availabilityCtrl.text = '$start – $end';
      });
    }
  }

  // ── Web file picker ──────────────────────────────────────────────────────
  void _pickFile({required bool isResume}) {
    final input = html.FileUploadInputElement()
      ..accept = '.pdf,.doc,.docx'
      ..click();

    input.onChange.listen((event) {
      final file = input.files?.first;
      if (file != null) {
        setState(() {
          if (isResume) {
            _resumeFileName = file.name;
          } else {
            _coverLetterFileName = file.name;
          }
        });
      }
    });
  }

  // ── Submit ───────────────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_resumeFileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload your resume to continue'),
          backgroundColor: AppColors.aluRed,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final appProvider = context.read<ApplicationProvider>();

    final application = ApplicationModel(
      id: '',
      opportunityId: widget.opportunity.id,
      opportunityTitle: widget.opportunity.title,
      startupId: widget.opportunity.startupId,
      startupName: widget.opportunity.startupName,
      startupLogoUrl: widget.opportunity.startupLogoUrl,
      studentId: auth.user?.uid ?? 'demo_user',
      studentName: _nameCtrl.text.trim(),
      coverLetter:
          'Resume: ${_resumeFileName ?? "N/A"}\nAvailability: ${_availabilityCtrl.text.trim()}',
      status: 'applied',
      appliedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (auth.user == null) {
      setState(() => _submitted = true);
      return;
    }

    final success = await appProvider.submitApplication(application);
    if (!mounted) return;
    if (success) {
      setState(() => _submitted = true);
    } else if (appProvider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(appProvider.error!),
            backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<ApplicationProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.aluNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Apply',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.w700, color: Colors.white)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(height: 3, color: AppColors.aluRed),
        ),
      ),
      body: _submitted ? _buildSuccess() : _buildForm(appProvider),
    );
  }

  // ── Success screen ───────────────────────────────────────────────────────
  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.aluNavy.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: AppColors.aluNavy, size: 60),
            ),
            const SizedBox(height: 24),
            Text('Application Submitted!',
                style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Text(
              'Your application to ${widget.opportunity.startupName} for "${widget.opportunity.title}" has been sent. You\'ll be notified of any updates.',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                  fontSize: 14, color: AppColors.textSecondary, height: 1.6),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('Back to Opportunities'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Form (2 steps) ───────────────────────────────────────────────────────
  Widget _buildForm(ApplicationProvider appProvider) {
    return Form(
      key: _formKey,
      child: CustomScrollView(
        slivers: [
          // Opportunity mini card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    StartupAvatar(
                        name: widget.opportunity.startupName, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.opportunity.title,
                              style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                          Text(widget.opportunity.startupName,
                              style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  color:
                                      Colors.white.withValues(alpha: 0.75))),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.aluRed,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(widget.opportunity.type,
                          style: GoogleFonts.outfit(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Step progress bar (2 steps)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _StepIndicator(
                  current: _currentStep, total: _totalSteps),
            ),
          ),

          // ── STEP 0: Personal Information ────────────────────────────────
          if (_currentStep == 0) ...[
            _sectionHeader('Personal Information',
                Icons.person_outline_rounded, 'Step 1 of 2'),
            _formPadding(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Full Name *'),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Amara Nwosu',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _label('Email Address *'),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'e.g. amara@alustudent.com',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Email is required';
                      }
                      if (!v.contains('@')) return 'Enter a valid email';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _label('Phone Number'),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: 'e.g. +250 700 000 000',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _label('Location / Address'),
                  TextFormField(
                    controller: _addressCtrl,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Kigali, Rwanda',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                ],
              ),
            ),
            _navButtons(
              showBack: false,
              onNext: () => setState(() => _currentStep = 1),
            ),
          ],

          // ── STEP 1: Documents (final step → Submit) ─────────────────────
          if (_currentStep == 1) ...[
            _sectionHeader(
                'Documents', Icons.folder_outlined, 'Step 2 of 2'),
            _formPadding(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Availability with real date range picker
                  _label('Availability *'),
                  GestureDetector(
                    onTap: _pickAvailability,
                    child: AbsorbPointer(
                      child: TextFormField(
                        controller: _availabilityCtrl,
                        decoration: InputDecoration(
                          hintText: 'Tap to select your availability dates',
                          prefixIcon: GestureDetector(
                            onTap: _pickAvailability,
                            child: const Icon(
                              Icons.calendar_today_outlined,
                              color: AppColors.aluNavy,
                            ),
                          ),
                          suffixIcon: _availabilityCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear,
                                      color: AppColors.textMuted, size: 18),
                                  onPressed: () => setState(
                                      () => _availabilityCtrl.clear()),
                                )
                              : null,
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Please select your availability'
                                : null,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Resume upload — real file picker
                  _label('Resume / CV *'),
                  const SizedBox(height: 4),
                  _FilePickerTile(
                    label: _resumeFileName ??
                        'Tap to upload your resume (PDF/DOCX)',
                    icon: Icons.description_outlined,
                    hasFile: _resumeFileName != null,
                    onTap: () => _pickFile(isResume: true),
                  ),
                  if (_resumeFileName == null) ...[
                    const SizedBox(height: 4),
                    Text('Resume is required',
                        style: GoogleFonts.outfit(
                            fontSize: 12, color: AppColors.aluRed)),
                  ],

                  const SizedBox(height: 20),

                  // Cover letter upload — real file picker
                  _label('Cover Letter (optional)'),
                  const SizedBox(height: 4),
                  _FilePickerTile(
                    label: _coverLetterFileName ??
                        'Tap to upload cover letter (PDF/DOCX)',
                    icon: Icons.attach_file_rounded,
                    hasFile: _coverLetterFileName != null,
                    onTap: () => _pickFile(isResume: false),
                  ),
                ],
              ),
            ),
            _navButtons(
              onBack: () => setState(() => _currentStep = 0),
              submitLabel: 'Submit Application',
              onSubmit: appProvider.isSubmitting ? null : _submit,
              isLoading: appProvider.isSubmitting,
            ),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  // ── Widget helpers ───────────────────────────────────────────────────────

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
      );

  SliverToBoxAdapter _sectionHeader(
      String title, IconData icon, String subtitle) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.aluNavy.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.aluNavy, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                Text(subtitle,
                    style: GoogleFonts.outfit(
                        fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  SliverToBoxAdapter _formPadding(Widget child) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: child,
      ),
    );
  }

  SliverToBoxAdapter _navButtons({
    VoidCallback? onBack,
    VoidCallback? onNext,
    VoidCallback? onSubmit,
    String? submitLabel,
    bool showBack = true,
    bool isLoading = false,
  }) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: Row(
          children: [
            if (showBack && onBack != null) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: onBack,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.aluNavy),
                    foregroundColor: AppColors.aluNavy,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Back',
                      style:
                          GoogleFonts.outfit(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: onSubmit ?? onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.aluRed,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(
                        submitLabel ?? 'Continue',
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontSize: 15),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Step progress bar ──────────────────────────────────────────────────────────
class _StepIndicator extends StatelessWidget {
  final int current;
  final int total;
  const _StepIndicator({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final done = i <= current;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < total - 1 ? 4 : 0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4,
              decoration: BoxDecoration(
                color: done ? AppColors.aluRed : AppColors.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ── File picker tile ───────────────────────────────────────────────────────────
class _FilePickerTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool hasFile;
  final VoidCallback onTap;

  const _FilePickerTile({
    required this.label,
    required this.icon,
    required this.hasFile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: hasFile
              ? AppColors.aluNavy.withValues(alpha: 0.06)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasFile
                ? AppColors.aluNavy.withValues(alpha: 0.3)
                : AppColors.cardBorder,
          ),
        ),
        child: Row(
          children: [
            Icon(
              hasFile ? Icons.check_circle_outline_rounded : icon,
              color:
                  hasFile ? AppColors.aluNavy : AppColors.textMuted,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: hasFile
                      ? AppColors.aluNavy
                      : AppColors.textSecondary,
                  fontWeight:
                      hasFile ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            Icon(
              hasFile ? Icons.edit_outlined : Icons.upload_file_rounded,
              color: AppColors.textMuted,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
