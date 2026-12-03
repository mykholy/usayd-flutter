import 'package:flutter/foundation.dart';

/// Registers attribution for the bundled photographs so they appear in the
/// standard licenses page (CC BY requires credit). See
/// `assets/images/IMAGE_CREDITS.md`.
void registerImageCredits() {
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      ['Photo: Al-Ghuri Minaret in Al-Azhar Mosque'],
      'Photo by upyernoz, via Wikimedia Commons. Licensed under CC BY 2.0 '
      '(https://creativecommons.org/licenses/by/2.0). Resized.',
    );
    yield const LicenseEntryWithLineBreaks(
      ['Photo: Al-Azhar Mihrab'],
      'Photo by Francesco Gasparetti, via Wikimedia Commons. Licensed under '
      'CC BY 2.0 (https://creativecommons.org/licenses/by/2.0). Resized.',
    );
    yield const LicenseEntryWithLineBreaks([
      'Photo: Al-Azhar (inside) 2006',
    ], 'Photo by Tentoila, via Wikimedia Commons. Public domain.');
  });
}
