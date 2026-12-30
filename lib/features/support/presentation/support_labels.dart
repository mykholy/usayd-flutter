import '../../../core/l10n/gen/app_localizations.dart';
import '../domain/entities/support_entities.dart';

String supportCategoryLabel(AppLocalizations l10n, SupportCategory c) =>
    l10n.supportCategory(c.name);

String ticketStatusLabel(AppLocalizations l10n, TicketStatus s) =>
    l10n.supportStatus(s.name);
