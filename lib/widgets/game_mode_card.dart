// lib/widgets/game_mode_card.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../l10n/l10n_extension.dart';
import 'admin_widgets.dart';

/// Card widget for displaying and editing game mode settings
class GameModeCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final bool isEnabled;
  final Widget settingsContent;
  final ValueChanged<bool> onEnabledChanged;
  final VoidCallback? onPreview;

  const GameModeCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.isEnabled,
    required this.settingsContent,
    required this.onEnabledChanged,
    this.onPreview,
  });

  @override
  State<GameModeCard> createState() => _GameModeCardState();
}

class _GameModeCardState extends State<GameModeCard> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isEnabled 
              ? widget.color.withOpacity(0.3) 
              : AdminColors.divider,
          width: 2,
        ),
        boxShadow: widget.isEnabled
            ? [
                BoxShadow(
                  color: widget.color.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.icon,
                      color: widget.color,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Title
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.cairo(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.isEnabled 
                              ? context.l10n.enabled 
                              : context.l10n.disabled,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: widget.isEnabled 
                                ? AdminColors.success 
                                : AdminColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Preview button
                  if (widget.onPreview != null && widget.isEnabled)
                    IconButton(
                      onPressed: widget.onPreview,
                      icon: const Icon(Icons.visibility_outlined),
                      color: AdminColors.accent,
                      tooltip: context.l10n.preview,
                    ),
                  
                  // Toggle switch
                  Switch(
                    value: widget.isEnabled,
                    onChanged: widget.onEnabledChanged,
                    activeColor: widget.color,
                  ),
                  
                  // Expand/Collapse icon
                  Icon(
                    _isExpanded 
                        ? Icons.keyboard_arrow_up 
                        : Icons.keyboard_arrow_down,
                    color: AdminColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          
          // Settings content (collapsible)
          if (_isExpanded && widget.isEnabled)
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  children: [
                    const Divider(color: AdminColors.divider),
                    const SizedBox(height: 16),
                    widget.settingsContent,
                  ],
                ),
              ),
            ).animate().fadeIn(),
        ],
      ),
    );
  }
}

/// Slider row for numeric settings
class SettingSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String? suffix;
  final String? description;
  final ValueChanged<double> onChanged;
  final Color? color;

  const SettingSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    this.suffix,
    this.description,
    required this.onChanged,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (description != null)
                  Text(
                    description!,
                    style: GoogleFonts.cairo(
                      color: AdminColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: (color ?? AdminColors.primary).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${value.toInt()}${suffix ?? ''}',
                style: GoogleFonts.cairo(
                  color: color ?? AdminColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: color ?? AdminColors.primary,
            inactiveTrackColor: (color ?? AdminColors.primary).withOpacity(0.2),
            thumbColor: color ?? AdminColors.primary,
            overlayColor: (color ?? AdminColors.primary).withOpacity(0.2),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

/// Toggle switch row for boolean settings
class SettingToggle extends StatelessWidget {
  final String label;
  final String? description;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? color;

  const SettingToggle({
    super.key,
    required this.label,
    this.description,
    required this.value,
    required this.onChanged,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    description!,
                    style: GoogleFonts.cairo(
                      color: AdminColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: color ?? AdminColors.success,
          ),
        ],
      ),
    );
  }
}

/// Chip selector for grid size
class GridSizeSelector extends StatelessWidget {
  final String selectedSize;
  final ValueChanged<String> onChanged;
  final Color? color;

  const GridSizeSelector({
    super.key,
    required this.selectedSize,
    required this.onChanged,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ['3x3', '4x4', '5x5'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.gridSize,
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: sizes.map((size) {
            final isSelected = size == selectedSize;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: InkWell(
                  onTap: () => onChanged(size),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (color ?? AdminColors.accent)
                          : AdminColors.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? (color ?? AdminColors.accent)
                            : AdminColors.divider,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.grid_4x4,
                          color: isSelected 
                              ? Colors.white 
                              : AdminColors.textSecondary,
                          size: 28,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          size,
                          style: GoogleFonts.cairo(
                            color: isSelected 
                                ? Colors.white 
                                : AdminColors.textSecondary,
                            fontWeight: isSelected 
                                ? FontWeight.bold 
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
