import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:medical_domain/medical_domain.dart';

import '../view_models/profile_editor_view_model.dart';
import '../view_models/profile_overview_state.dart';
import '../view_models/demo_profile.dart';
import 'profile_editor.dart';
import 'profile_preview.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../presentation/demo_catalog.dart';
import '../../../../presentation/context_chart_data.dart';
import '../../../../presentation/reference_labels.dart';
import '../../../../presentation/reference_widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    required this.catalog,
    this.onAddEvent,
    this.onDiary,
    this.localProfile,
    this.medications = const [],
    this.measurements = const [],
    this.analysisDates = const [],
    this.onSaveProfile,
    this.onPreviewSave,
    this.newId,
    this.onMedication,
    this.onWeight,
    this.onDocuments,
    this.extraChildren = const [],
    super.key,
  });
  final DemoCatalog catalog;
  final MedicalProfile? localProfile;
  final List<Widget> extraChildren;
  final List<MedicationCourse> medications;
  final List<HomeMeasurement> measurements;
  final List<CalendarDate> analysisDates;
  final Future<bool> Function(MedicalProfile, String)? onSaveProfile;
  final Future<void> Function()? onPreviewSave;
  final String Function()? newId;
  final VoidCallback? onMedication, onWeight, onDocuments;
  final VoidCallback? onAddEvent, onDiary;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), p = OrangePalette.of(context);
    final state = ProfileOverviewState(
      localProfile ?? demoProfile(catalog),
      medications,
      measurements,
    );
    ProfileCompletion completion(int section) {
      if (localProfile == null && (section == 2 || section == 3)) {
        final rows = catalog.events[section == 2 ? 'med' : 'weight'] as List;
        if (rows.isEmpty) return ProfileCompletion.empty;
        final filled = section == 2
            ? rows.every((row) => row['n'] != null && row['f'] != null)
            : rows.every(
                (row) =>
                    row['d'] != null &&
                    (double.tryParse(row['kg'].toString()) ?? 0) > 0,
              );
        return filled ? ProfileCompletion.filled : ProfileCompletion.partial;
      }
      return state.completion(section);
    }

    final completeness =
        (List.generate(
                  9,
                  completion,
                ).where((status) => status == ProfileCompletion.filled).length /
                9 *
                100)
            .round();
    Widget profileTile(int i) {
      final status = completion(i);
      final (
        surface,
        border,
        stripe,
        iconSurface,
        iconColor,
      ) = switch (status) {
        ProfileCompletion.filled => (
          p.profileFilledSurface,
          p.profileFilledBorder,
          p.profileFilledStripe,
          p.profileFilledIconSurface,
          p.profileFilledIcon,
        ),
        ProfileCompletion.partial => (
          p.profilePartialSurface,
          p.profilePartialBorder,
          p.profilePartialStripe,
          p.profilePartialIconSurface,
          p.profilePartialIcon,
        ),
        ProfileCompletion.empty => (
          p.card,
          p.line,
          null,
          p.accentSoft,
          p.accentInk,
        ),
      };
      return SpotlightAnchor(
        id: 'profile-$i',
        child: ColorTile(
          quiet: true,
          title: profileTitle(context, i),
          subtitle: profileSubtitle(context, i),
          icon: SvgPicture.asset(
            'assets/icons/profile_${['cmp', 'base', 'med', 'weight', 'ill', 'hosp', 'all', 'health', 'life', 'docs'][i]}.svg',
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          ),
          color: iconColor,
          surface: surface,
          borderColor: border,
          leadingStripe: stripe,
          iconSurface: iconSurface,
          footer: _ProfileFooter(
            summary: localProfile == null
                ? catalog.profileCards[i].split('\n').skip(2).firstOrNull ?? ''
                : i == 9
                ? ''
                : l.profileEntries(state.count(i)),
            completion: status,
            documents: i == 9 && onDocuments == null,
          ),
          onTap: () => _open(context, i),
        ),
      );
    }

    return ReferencePage(
      showDemoNotice: localProfile == null,
      children: [
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeading(l.profile),
              const SizedBox(height: 5),
              Text(
                l.profileOverview,
                style: TextStyle(
                  color: p.secondary,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l.profileFilledPercent(completeness),
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: completeness / 100,
                  minHeight: 3,
                  color: p.accent,
                  backgroundColor: p.accentSoft,
                ),
              ),
              QuietFold(
                compact: true,

                title: Text(l.profileHelp),
                children: [Text(l.profileHelpBody)],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: onDiary,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.accentSoft,
              border: Border.all(color: p.line),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.menu_book_outlined, color: p.accent, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.measurementDiary,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        l.diaryTileSubtitle,
                        style: TextStyle(fontSize: 11, color: p.secondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        AdaptiveTiles(
          children: [
            for (final i in [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]) profileTile(i),
          ],
        ),
        ...extraChildren,
      ],
    );
  }

  void _open(BuildContext context, int index) {
    final l = AppLocalizations.of(context);
    if (index == 2 && onMedication != null) {
      onMedication!();
      return;
    }
    if (index == 3 && onWeight != null) {
      onWeight!();
      return;
    }
    if (index == 9) {
      if (onDocuments != null) {
        onDocuments!();
      } else {
        showUnavailable(context, l.profileDocuments);
      }
      return;
    }
    if (index == 2 || index == 3) {
      showDemoCourses(
        context,
        catalog,
        weight: index == 3,
        onSaveAttempt: onPreviewSave,
      );
      return;
    }
    var sequence = 0;
    showProfileSectionEditor(
      context,
      title: profileTitle(context, index),
      section: ProfileSection.values[index],
      analysisDates: localProfile == null
          ? catalog.dates.map(demoCalendarDate).toList()
          : analysisDates,
      profile: localProfile ?? demoProfile(catalog),
      newId: newId ?? () => 'preview-${sequence++}',
      save:
          onSaveProfile ??
          (profile, operation) async {
            await onPreviewSave?.call();
            return false;
          },
    );
  }
}

class _ProfileFooter extends StatelessWidget {
  const _ProfileFooter({
    required this.summary,
    required this.completion,
    required this.documents,
  });
  final String summary;
  final ProfileCompletion completion;
  final bool documents;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = OrangePalette.of(context);
    final (label, color, background) = switch (completion) {
      ProfileCompletion.filled => (l.filled, p.green, p.greenSoft),
      ProfileCompletion.partial => (
        l.profilePartiallyFilled,
        p.profilePartialPillInk,
        p.profilePartialPill,
      ),
      ProfileCompletion.empty => (
        documents ? l.comingSoon : l.profileNotFilled,
        p.muted,
        p.mutedSurface,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (summary.isNotEmpty) ...[
          Text(summary, style: TextStyle(fontSize: 11.5, color: p.muted)),
          const SizedBox(height: 7),
        ],
        StatusPill(label: label, color: color, background: background),
      ],
    );
  }
}
