import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/startup_provider.dart';
import '../../core/constants/app_constants.dart';

class PostOpportunityScreen extends StatefulWidget {
  const PostOpportunityScreen({super.key});

  @override
  State<PostOpportunityScreen> createState() => _PostOpportunityScreenState();
}

class _PostOpportunityScreenState extends State<PostOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _skillsCtrl = TextEditingController();

  String _category = 'Engineering';
  String _type = 'Part-time';
  String _location = 'On-campus';
  final List<String> _skills = [];
  bool _posted = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _hoursCtrl.dispose();
    _durationCtrl.dispose();
    _skillsCtrl.dispose();
    super.dispose();
  }

  void _addSkill(String skill) {
    final trimmed = skill.trim();
    if (trimmed.isNotEmpty && !_skills.contains(trimmed)) {
      setState(() {
        _skills.add(trimmed);
        _skillsCtrl.clear();
      });
    }
  }

  Future<void> _post() async {
    if (!_formKey.currentState!.validate()) return;
    final startupProvider = context.read<StartupProvider>();
    final success = await startupProvider.postOpportunity(
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      skills: _skills,
      type: _type,
      location: _location,
      weeklyHours: _hoursCtrl.text.trim().isEmpty ? null : _hoursCtrl.text.trim(),
      duration: _durationCtrl.text.trim().isEmpty ? null : _durationCtrl.text.trim(),
    );
    if (!mounted) return;
    if (success || startupProvider.startup == null) {
      // demo mode: always show success
      setState(() => _posted = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final startupProvider = context.watch<StartupProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Post Opportunity',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
      ),
      body: _posted ? _buildSuccess() : _buildForm(startupProvider),
    );
  }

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
              decoration: const BoxDecoration(
                color: Color(0xFFEDE7F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 60),
            ),
            const SizedBox(height: 24),
            Text('Opportunity Posted!',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Text(
              'Your opportunity is now live and students can discover and apply for it.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.6),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back to Dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(StartupProvider startupProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Role title *',
                hintText: 'e.g. Flutter Developer Intern',
                prefixIcon: Icon(Icons.work_outline_rounded),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Title is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Description *',
                hintText: 'What will the intern work on? What will they learn?',
                alignLabelWithHint: true,
              ),
              validator: (v) {
                if (v == null || v.trim().length < 30) {
                  return 'Please write at least 30 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: AppConstants.categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: AppConstants.opportunityTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) => setState(() => _type = v!),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _location,
                    decoration: const InputDecoration(labelText: 'Location'),
                    items: AppConstants.locations
                        .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                        .toList(),
                    onChanged: (v) => setState(() => _location = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _hoursCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Weekly hours', hintText: 'e.g. 8–10 hrs'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _durationCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Duration', hintText: 'e.g. 3 months'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Skills input
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _skillsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Add a skill',
                      hintText: 'e.g. Flutter',
                      prefixIcon: Icon(Icons.add_circle_outline_rounded),
                    ),
                    onFieldSubmitted: _addSkill,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _addSkill(_skillsCtrl.text),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  ),
                  child: const Icon(Icons.add_rounded, color: Colors.white),
                ),
              ],
            ),
            if (_skills.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _skills
                    .map((s) => Chip(
                          label: Text(s),
                          deleteIcon: const Icon(Icons.close_rounded, size: 14),
                          onDeleted: () => setState(() => _skills.remove(s)),
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          labelStyle: GoogleFonts.plusJakartaSans(
                              color: AppColors.primary, fontSize: 12),
                          side: BorderSide(
                              color: AppColors.primary.withValues(alpha: 0.3)),
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: startupProvider.isSaving ? null : _post,
                child: startupProvider.isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Post Opportunity'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
