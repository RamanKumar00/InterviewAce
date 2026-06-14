import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/neon_text_field.dart';
import '../../../auth/login/widgets/ai_character_widget.dart';

class RoleOption {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const RoleOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

const _roles = [
  RoleOption(
    title: 'Flutter Developer',
    subtitle: 'Mobile & cross-platform',
    icon: Icons.phone_android_rounded,
    color: AppColors.cyan,
  ),
  RoleOption(
    title: 'Backend Developer',
    subtitle: 'APIs & server-side',
    icon: Icons.dns_rounded,
    color: AppColors.purple,
  ),
  RoleOption(
    title: 'Full Stack Developer',
    subtitle: 'End-to-end engineering',
    icon: Icons.layers_rounded,
    color: AppColors.blue,
  ),
  RoleOption(
    title: 'Software Engineer',
    subtitle: 'General engineering',
    icon: Icons.code_rounded,
    color: AppColors.purpleLight,
  ),
  RoleOption(
    title: 'Data Scientist',
    subtitle: 'ML & analytics',
    icon: Icons.bar_chart_rounded,
    color: AppColors.cyanLight,
  ),
  RoleOption(
    title: 'Other',
    subtitle: 'Custom role',
    icon: Icons.edit_rounded,
    color: AppColors.textMuted,
  ),
];

class Step2RoleSelection extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;
  final ValueChanged<String> onRoleSelected;

  const Step2RoleSelection({
    super.key,
    required this.onNext,
    required this.onBack,
    required this.onRoleSelected,
  });

  @override
  State<Step2RoleSelection> createState() => _Step2RoleSelectionState();
}

class _Step2RoleSelectionState extends State<Step2RoleSelection> {
  int? _selectedIndex;
  CharacterState _charState = CharacterState.idle;
  final TextEditingController _customRoleController = TextEditingController();

  @override
  void dispose() {
    _customRoleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final charSize = (h * 0.16).clamp(80.0, 130.0);
        final vGap = (h * 0.015).clamp(4.0, 16.0);
        
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: h),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
              SizedBox(height: vGap),

              AiCharacterWidget(state: _charState, size: charSize)
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .scale(begin: const Offset(0.7, 0.7), curve: Curves.elasticOut),

              SizedBox(height: vGap),

              Text(
                'What role are you\npreparing for?',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: (h * 0.03).clamp(18.0, 24.0),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.2),

              SizedBox(height: vGap * 0.5),

              Text(
                "I'll tailor your interview strategy accordingly.",
                style: GoogleFonts.spaceGrotesk(
                  fontSize: (h * 0.016).clamp(12.0, 14.0),
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 300.ms),

              SizedBox(height: vGap * 1.5),

              // Role cards
              ...List.generate(_roles.length, (i) {
                final role = _roles[i];
                final selected = _selectedIndex == i;
                return Padding(
                  padding: EdgeInsets.only(bottom: (h * 0.012).clamp(4.0, 12.0)),
                  child: SizedBox(
                    height: (h * 0.08).clamp(50.0, 70.0),
                    child: _RoleCard(
                      role: role,
                      isSelected: selected,
                      onTap: () {
                        setState(() {
                          _selectedIndex = i;
                          _charState = CharacterState.thumbsUp;
                        });
                        if (role.title != 'Other') {
                          widget.onRoleSelected(role.title);
                        } else {
                          widget.onRoleSelected(_customRoleController.text.trim());
                        }
                        Future.delayed(const Duration(milliseconds: 800), () {
                          if (mounted) {
                            setState(() => _charState = CharacterState.happy);
                          }
                        });
                      },
                    ),
                  )
                      .animate(delay: Duration(milliseconds: 400 + i * 80))
                      .fadeIn(duration: 400.ms)
                      .slideX(begin: 0.2),
                );
              }),

              if (_selectedIndex != null && _roles[_selectedIndex!].title == 'Other')
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: NeonTextField(
                    controller: _customRoleController,
                    label: 'Specify your role',
                    hint: 'e.g., Product Manager, UX Designer',
                    onChanged: (val) {
                      widget.onRoleSelected(val.trim());
                      setState(() {}); // refresh to enable continue button
                    },
                  ).animate().fadeIn().slideY(begin: -0.1),
                ),

              SizedBox(height: vGap * 1.5),

              SizedBox(
                height: (h * 0.065).clamp(44.0, 56.0),
                child: _selectedIndex != null && 
                       (_roles[_selectedIndex!].title != 'Other' || _customRoleController.text.trim().isNotEmpty)
                  ? GradientButton(
                      label: 'Continue',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: widget.onNext,
                      height: (h * 0.065).clamp(44.0, 56.0),
                    )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .scale(begin: const Offset(0.9, 0.9), curve: Curves.elasticOut)
                  : const SizedBox(),
              ),

              SizedBox(height: vGap * 0.8),

              TextButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back, size: 16, color: AppColors.textMuted),
                label: Text(
                  'Back',
                  style: GoogleFonts.spaceGrotesk(
                    color: AppColors.textMuted,
                    fontSize: (h * 0.016).clamp(12.0, 14.0),
                  ),
                ),
              ),
              
              SizedBox(height: vGap),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RoleCard extends StatefulWidget {
  final RoleOption role;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(_RoleCard old) {
    super.didUpdateWidget(old);
    if (widget.isSelected && !old.isSelected) {
      _controller.forward().then((_) => _controller.reverse());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isSelected
                  ? widget.role.color
                  : AppColors.glassBorder,
              width: widget.isSelected ? 1.5 : 1,
            ),
            gradient: widget.isSelected
                ? LinearGradient(
                    colors: [
                      widget.role.color.withValues(alpha: 0.15),
                      AppColors.glassFill,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : const LinearGradient(colors: [
                    AppColors.glassFill,
                    AppColors.glassFill,
                  ]),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: widget.role.color.withValues(alpha: 0.25),
                      blurRadius: 20,
                      spreadRadius: 0,
                    ),
                  ]
                : [],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.isSelected
                        ? widget.role.color.withValues(alpha: 0.2)
                        : AppColors.glassFill,
                    border: Border.all(
                      color: widget.isSelected
                          ? widget.role.color
                          : AppColors.glassBorder,
                    ),
                    boxShadow: widget.isSelected
                        ? [
                            BoxShadow(
                              color: widget.role.color.withValues(alpha: 0.4),
                              blurRadius: 12,
                            )
                          ]
                        : [],
                  ),
                  child: Icon(
                    widget.role.icon,
                    color: widget.isSelected
                        ? widget.role.color
                        : AppColors.textMuted,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.role.title,
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: widget.isSelected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        widget.role.subtitle,
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 11,
                          color: widget.isSelected
                              ? widget.role.color
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.isSelected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: widget.role.color,
                    size: 22,
                  ).animate().scale(
                      begin: const Offset(0, 0), curve: Curves.elasticOut),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
