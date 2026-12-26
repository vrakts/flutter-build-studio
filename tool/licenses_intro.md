# Άδειες λογισμικού τρίτων (Third-party licenses)

Το Flutter Build Studio έχει άδεια [MIT](LICENSE). Περιέχει όμως και λογισμικό άλλων δημιουργών, που μένει δικό τους
και ακολουθεί τις δικές τους άδειες. Εδώ είναι ποιο είναι, από πού έρχεται και το πλήρες κείμενο κάθε άδειας.
Τα ίδια κείμενα φαίνονται και μέσα στην εφαρμογή: Ρυθμίσεις → Άδειες χρήσης.

*Flutter Build Studio is MIT licensed. It contains the software of others listed below, under their own licenses.
The app shows the same texts under Settings → Licenses.*

## Τι σημαίνει στην πράξη

- **MIT, BSD, Apache-2.0:** ελεύθερη χρήση και διανομή, και εμπορική, αρκεί να μένουν οι σημειώσεις πνευματικών
  δικαιωμάτων. Γι' αυτό το αρχείο αυτό μπαίνει σε κάθε λήψη. Μην το αφαιρέσεις αν μοιράσεις το πρόγραμμα.
- **MPL-2.0 (`dbus`):** το ίδιο, και επιπλέον ο πηγαίος κώδικας του πακέτου πρέπει να είναι διαθέσιμος. Το
  χρησιμοποιούμε χωρίς αλλαγές, και ο κώδικάς του είναι στον σύνδεσμο του πίνακα.
- **Visual C++ Runtime:** κλειστό λογισμικό της Microsoft που επιτρέπεται να διανέμεται μαζί με προγράμματα.

Η περίληψη είναι για ευκολία. Ισχύουν τα κείμενα των αδειών.

## Flutter και γραμματοσειρές

| Τι | Πού μπαίνει | Άδεια | Site |
|---|---|---|---|
| Flutter (framework, engine, εργαλεία) και Dart | παντού | [BSD-3-Clause](https://github.com/flutter/flutter/blob/master/LICENSE) | <https://flutter.dev> |
| Βιβλιοθήκες μέσα στο Flutter engine (Skia, ICU, HarfBuzz, FreeType κ.ά.) | παντού | [διάφορες ανοιχτές](https://github.com/flutter/flutter/tree/master/engine/src/flutter/sky/packages/sky_engine) | πλήρη κείμενα στην εφαρμογή, Ρυθμίσεις → Άδειες χρήσης |
| Material Icons | παντού | [Apache-2.0](https://github.com/google/material-design-icons/blob/master/LICENSE) | <https://fonts.google.com/icons> |

## Μόνο στη λήψη για Windows

| Τι | Αρχεία | Άδεια | Site |
|---|---|---|---|
| Microsoft Visual C++ Runtime | `msvcp140.dll`, `vcruntime140.dll`, `vcruntime140_1.dll` | [όροι του Visual Studio](https://visualstudio.microsoft.com/license-terms/) και [λίστα αρχείων που επιτρέπεται να διανέμονται](https://learn.microsoft.com/visualstudio/releases/2022/redistribution) | <https://learn.microsoft.com/cpp/windows/latest-supported-vc-redist> |

## Δεν περιέχονται, τα έχει ο υπολογιστής σου

Το πρόγραμμα τα χρησιμοποιεί αν υπάρχουν, αλλά δεν τα μοιράζουμε. Τα εγκαθιστάς εσύ και δέχεσαι τους όρους τους.

- [Flutter SDK](https://docs.flutter.dev/install), [Git](https://git-scm.com) (GPL-2.0)
- [Android Studio και SDK](https://developer.android.com/studio/terms), [Visual Studio](https://visualstudio.microsoft.com/license-terms/)
- [Xcode](https://www.apple.com/legal/sla/), [CocoaPods](https://cocoapods.org) (MIT)
- Linux: [GTK 3](https://www.gtk.org) (LGPL-2.1), libnotify (LGPL-2.1), xdg-utils (MIT)

## Πακέτα Dart

Κάποια αφορούν μόνο ένα λειτουργικό, αλλά αναφέρονται όλα.

