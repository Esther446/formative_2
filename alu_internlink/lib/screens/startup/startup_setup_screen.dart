import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/startup_provider.dart';
import '../shell/main_shell.dart';

class StartupSetupScreen extends StatefulWidget {
  const StartupSetupScreen({super.key});

  @override
  State<StartupSetupScreen> createState() => _StartupSetupScreenState();
}

class _StartupSetupScreenState extends State<StartupSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _taglineCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  String _category = 'Technology';
  int _teamSize = 2;

  static const _categories = [
    'Technology', 'EdTech', 'FinTech', 'AgriTech', 'HealthTech',
    'E-Commerce', 'Media', 'Social Impact', 'Other'
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _taglineCtrl.dispose();
    _descCtrl.dispose();
    _websiteCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final startupProvider = context.read<StartupProvider>();

    await startupProvider.createStartup(
      ownerId: auth.user?.uid ?? 'demo',
      name: _nameCtrl.text.trim(),
      tagline: _taglineCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      teamSize: _teamSize,
      website: _websiteCtrl.text.trim().isEmpty ? null : _websiteCtrl.text.trim(),
    );

    if (!mounted) return;
    // Navigate to main shell regardless (demo mode friendly)
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final startupProvider = context.watch<StartupProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Set Up Your Startup',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress indicator
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: AppTheme.cardGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.rocket_launch_rounded,
                        color: Colors.white, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Create your startup profile',
                              style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14)),
                          Text(
                            'Complete this to start posting opportunities.',
                            style: GoogleFonts.plusJakartaSans(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Startup name *',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Startup name is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _taglineCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tagline *',
                  prefixIcon: Icon(Icons.short_text_rounded),
                  hintText: 'e.g. Building Africa\'s next EdTech platform',
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Tagline is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  hintText: 'What problem does your startup solve?',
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
              // Category dropdown
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 16),
              // Team size
              Row(
                children: [
                  Expanded(
                    child: Text('Team size: $_teamSize',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 14, color: AppColors.textSecondary)),
                  ),
                  Slider(
                    value: _teamSize.toDouble(),
                    min: 1,
                    max: 20,
                    divisions: 19,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _teamSize = v.round()),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _websiteCtrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Website (optional)',
                  prefixIcon: Icon(Icons.link_rounded),
                  hintText: 'https://yourstartup.com',
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: startupProvider.isSaving ? null : _create,
                  child: startupProvider.isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('Create Startup Profile'),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const MainShell()),
                  ),
                  child: Text('Skip for now',
                      style: GoogleFonts.plusJakartaSans(
                          color: AppColors.textSecondary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
