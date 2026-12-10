import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scora/app/core/services/ad_service.dart';
import 'package:scora/app/core/services/analytics_service.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../competitions/providers/competitions_provider.dart';
import '../../notifications/providers/notification_provider.dart';
import '../providers/fixtures_provider.dart';
import '../widgets/competition_filter_chips.dart';
import '../widgets/competition_section.dart';
import '../widgets/date_picker_strip.dart';

class FixturesPage extends StatelessWidget {
  const FixturesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.scoraColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scora'),
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              final isDark = themeProvider.isDarkMode;
              return IconButton(
                tooltip: isDark
                    ? 'Switch to light mode'
                    : 'Switch to dark mode',
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
                onPressed: themeProvider.toggleTheme,
              );
            },
          ),
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              if (authProvider.isAuthenticated) {
                return IconButton(
                  tooltip: 'Account',
                  icon: Icon(Icons.person, color: colors.accentBlue),
                  onPressed: () => _showProfileSheet(context),
                );
              }
              return IconButton(
                tooltip: 'Sign In',
                icon: const Icon(Icons.person_outline_rounded),
                onPressed: () => context.push('/signin'),
              );
            },
          ),
          IconButton(
            tooltip: 'Notification Channels',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => _showNotificationSettings(context),
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              throw Exception('Test error');
              // context.read<FixturesProvider>().fetchMatches(forceRefresh: true);
            },
          ),
        ],
      ),
      body: Consumer<FixturesProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              DatePickerStrip(
                selectedDate: provider.selectedDate,
                onDateSelected: provider.selectDate,
                hasLive: provider.hasLiveMatches,
              ),
              CompetitionFilterChips(
                competitions: context
                    .watch<CompetitionsProvider>()
                    .competitions,
                selectedCode: provider.selectedCompetitionCode,
                onSelected: provider.selectCompetition,
              ),
              Divider(color: colors.divider, height: 1),
              Expanded(child: _buildBody(context, provider, colors)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    FixturesProvider provider,
    ScoraColors colors,
  ) {
    if (provider.isLoading && provider.allMatches.isEmpty) {
      return Center(child: CircularProgressIndicator(color: colors.accentBlue));
    }

    if (provider.errorMessage != null && provider.allMatches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: colors.liveRed, size: 48),
              const SizedBox(height: 16),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => provider.fetchMatches(forceRefresh: true),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.groupedMatches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.sports_soccer_outlined,
              color: colors.textMuted,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              'No matches scheduled for this day',
              style: TextStyle(color: colors.textSecondary, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.fetchMatches(forceRefresh: true),
      color: colors.accentBlue,
      backgroundColor: colors.card,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: provider.groupedMatches.length,
        itemBuilder: (context, index) {
          final entry = provider.groupedMatches.entries.elementAt(index);
          return CompetitionSection(
            key: ValueKey('comp_${entry.key.code}'),
            competition: entry.key,
            matches: entry.value,
            onMatchTap: (match) {
              AnalyticsService.instance.logMatchClick(
                matchId: match.id,
                homeTeam: match.homeTeam.name,
                awayTeam: match.awayTeam.name,
                competitionCode: match.competition.code,
                status: match.status.toApiString(),
              );

              AdService.instance.onMatchOpend(
                onContinue: () {
                  context.push('/match/${match.id}');
                },
              );
            },
            onHeaderTap: () {
              context.push(
                '/competition/${entry.key.code}',
                extra: entry.key.name,
              );
            },
          );
        },
      ),
    );
  }

  void _showProfileSheet(BuildContext context) {
    final colors = context.scoraColors;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Consumer3<AuthProvider, NotificationProvider, ThemeProvider>(
          builder: (context, authProvider, notifProvider, themeProvider, _) {
            final email = authProvider.currentUserEmail ?? 'fan@scora.app';
            final name = authProvider.currentUserDisplayName ?? 'Scora Fan';

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: colors.accentBlue.withValues(
                          alpha: 0.16,
                        ),
                        child: Icon(
                          Icons.person_rounded,
                          color: colors.accentBlue,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              email,
                              style: TextStyle(
                                fontSize: 13,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: colors.textSecondary),
                        onPressed: () => Navigator.pop(sheetContext),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Followed Matches',
                                style: TextStyle(color: colors.textSecondary),
                              ),
                              Text(
                                '${notifProvider.subscribedMatchIds.length}',
                                style: TextStyle(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Followed Leagues',
                                style: TextStyle(color: colors.textSecondary),
                              ),
                              Text(
                                '${notifProvider.subscribedCompetitionCodes.length}',
                                style: TextStyle(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Dark Mode',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                            value: themeProvider.isDarkMode,
                            activeThumbColor: colors.accentBlue,
                            onChanged: (_) => themeProvider.toggleTheme(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      icon: Icon(Icons.logout_rounded, color: colors.liveRed),
                      label: Text(
                        'Sign Out',
                        style: TextStyle(
                          color: colors.liveRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: colors.liveRed.withValues(alpha: 0.5),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: authProvider.isLoading
                          ? null
                          : () async {
                              await authProvider.signOut();
                              if (sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              }
                            },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showNotificationSettings(BuildContext context) {
    final colors = context.scoraColors;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Consumer<NotificationProvider>(
          builder: (context, notifProvider, _) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.notifications_active_rounded,
                        color: colors.accentBlue,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Notification Channels',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(Icons.close, color: colors.textSecondary),
                        onPressed: () => Navigator.pop(sheetContext),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'All Live Goals Broadcast',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          'Receive instant notifications for any goal across all free leagues.',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                        value: notifProvider.allGoalsEnabled,
                        activeThumbColor: colors.accentBlue,
                        onChanged: (_) => notifProvider.toggleAllGoals(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Active Subscriptions: ${notifProvider.subscribedMatchIds.length} match(es), ${notifProvider.subscribedCompetitionCodes.length} league(s)',
                    style: TextStyle(fontSize: 13, color: colors.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tip: Tap the bell icon on any match or league page to follow specific fixtures.',
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
