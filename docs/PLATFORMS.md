# Windows, macOS και Linux: τι ισχύει στο καθένα

> **Η εκτέλεση σε macOS και Linux ΔΕΝ έχει δοκιμαστεί από άνθρωπο σε πραγματικό υπολογιστή.**
> Σε κάθε έκδοση, τα μηχανήματα του GitHub τρέχουν τα tests, χτίζουν το πρόγραμμα, το ανοίγουν και χτίζουν με αυτό ένα
> δοκιμαστικό project. Δεν ελέγχονται εκεί: κλικ, επιλογή φακέλου, drag & drop, ειδοποιήσεις, άνοιγμα τερματικού,
> εγκατάσταση σε κινητό, builds για Android και iOS. Χρησιμοποίησέ το με δική σου ευθύνη και γράψε ό,τι βρεις στα
> [Issues](https://github.com/vrakts/flutter-build-studio/issues).

*Running on macOS and Linux has **not** been tested by a person on a real computer, only by automated checks.*

| | Windows | macOS | Linux |
|---|---|---|---|
| Δοκιμασμένο από άνθρωπο | ναι | **όχι** | **όχι** |
| Αυτόματα tests, build και άνοιγμα στο GitHub | ναι | ναι | ναι |
| Τι χτίζει | Windows, Android, Web | macOS, iOS, Android, Web | Linux, Android, Web |
| Ένδειξη χρήσης CPU | ναι | ναι | ναι |
| Όριο CPU | ναι | δεν υπάρχει, κρύβεται | δεν υπάρχει, κρύβεται |
| Κουμπί «Εκτέλεση» μετά το build | ναι | όχι | όχι |
| Προειδοποίηση στο πρώτο άνοιγμα | πιθανή (SmartScreen) | **ναι, χρειάζεται δική σου ενέργεια** | όχι |

Το Flutter χτίζει εφαρμογή Windows μόνο σε Windows, Linux μόνο σε Linux, και macOS/iOS μόνο σε Mac. Αυτό δεν αλλάζει
με καμία ρύθμιση του Build Studio.

## macOS

**Χρειάζεται:** macOS 12 ή νεότερο, για Mac με Apple Silicon ή Intel.

### Τι πρέπει να κάνεις εσύ
1. Αποσυμπίεσε το zip και μετέφερε το `Flutter Build Studio.app` στον φάκελο Applications.
2. **Πρώτο άνοιγμα.** Το πρόγραμμα δεν έχει υπογραφή Apple, οπότε το macOS θα το μπλοκάρει. Άνοιξέ το μία φορά, κλείσε
   το μήνυμα, και πήγαινε System Settings → Privacy & Security → **Open Anyway**. Το ίδιο από το Terminal:
   ```
   xattr -dr com.apple.quarantine "/Applications/Flutter Build Studio.app"
   ```
   Κάν' το μόνο για αρχείο που κατέβασες από τα Releases αυτού του repository.
3. **Άδειες.** Το macOS μπορεί να ρωτήσει για πρόσβαση στα Documents, Desktop ή Downloads και για έλεγχο του
   Terminal. Αν αρνηθείς, δεν θα βλέπει τα project που είναι εκεί. Αλλάζει στο Privacy & Security.
4. **Εργαλεία.** Για macOS και iOS εγκατέστησε το Xcode από το App Store, άνοιξέ το μία φορά, και τρέξε:
   ```
   sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
   sudo xcodebuild -license
   ```
   Κάποια plugins χρειάζονται και [CocoaPods](https://cocoapods.org).

### Χρεώσεις
| Τι | Κόστος |
|---|---|
| Χρήση του Build Studio, Xcode, build για macOS, δοκιμή σε δικό σου iPhone με Apple ID | δωρεάν |
| [Apple Developer Program](https://developer.apple.com/programs/): App Store, TestFlight, IPA για άλλους, υπογραφή και notarization ώστε να μην εμφανίζεται προειδοποίηση | 99 $ τον χρόνο |
| Mac | χρειάζεται για κάθε build macOS ή iOS |

### Περιορισμοί
- Δεν υπάρχει όριο CPU.
- Το «iOS» χτίζεται χωρίς υπογραφή και δεν εγκαθίσταται σε συσκευή. Το «iOS IPA» θέλει ρυθμισμένη υπογραφή στο Xcode.
- Η ειδοποίηση εμφανίζεται με το όνομα «Script Editor», και πρέπει να επιτρέπεται στα Notifications.
- Οι συντομεύσεις είναι με ⌘ αντί για Ctrl.

## Linux

**Χρειάζεται:** 64-bit Intel/AMD (x64), με glibc 2.39 ή νεότερη, όπως Ubuntu 24.04, Debian 13 ή Fedora 40. Για ARM
χτίσε το μόνος σου από τον κώδικα.

### Τι πρέπει να κάνεις εσύ
1. Αποσυμπίεσε και άνοιξε:
   ```
   tar -xzf FlutterBuildStudio-*-linux-x64.tar.gz
   cd FlutterBuildStudio-*-linux-x64
   ./flutter_build_studio
   ```
   Αν πει «Permission denied»: `chmod +x flutter_build_studio`. Κράτα όλο τον φάκελο μαζί.
2. Σε Ubuntu με γραφικό περιβάλλον υπάρχουν συνήθως ήδη όσα χρειάζεται. Αν λείπουν:
   ```
   sudo apt install libgtk-3-0t64 xdg-utils libnotify-bin git curl unzip
   ```
3. Για να **χτίζεις** εφαρμογές Linux:
   ```
   sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev
   ```
4. Για εγκατάσταση σε κινητό, το adb μπορεί να χρειάζεται κανόνες udev:
   `sudo apt install android-sdk-platform-tools-common` και αποσύνδεση/σύνδεση του κινητού.

### Χρεώσεις
Καμία.

### Περιορισμοί
- Δεν υπάρχει όριο CPU.
- Δεν μπαίνει στο μενού εφαρμογών, και δεν υπάρχει πακέτο deb, rpm, Flatpak ή Snap.
- Το άνοιγμα τερματικού δοκιμάζει τα x-terminal-emulator, GNOME Terminal, Konsole, Xfce Terminal και xterm.

## Windows

**Χρειάζεται:** Windows 10 ή 11, 64-bit.

- **SmartScreen:** το πρόγραμμα δεν έχει ψηφιακή υπογραφή. Αν εμφανιστεί προειδοποίηση: More info → Run anyway.
- Για build εφαρμογών Windows χρειάζεται το Visual Studio με το «Desktop development with C++». Η έκδοση Community
  είναι δωρεάν για ιδιώτες, εκπαίδευση, ανοιχτό λογισμικό και μικρές ομάδες, με τους
  [όρους της Microsoft](https://visualstudio.microsoft.com/license-terms/).

## Για όλα τα συστήματα

- **PATH (macOS και Linux):** η εφαρμογή ρωτά το shell σου για το PATH, ώστε να βρίσκει ό,τι βρίσκει και το
  τερματικό. Αν πάλι δεν βρει το Flutter, διάλεξέ το από το Διαγνωστικό.
- **Google Play:** για δημοσίευση χρειάζεται [λογαριασμός](https://play.google.com/console/signup) με 25 $, μία φορά.
- **GitHub Actions:** τα κανονικά μηχανήματα είναι δωρεάν σε δημόσια repositories. Αν κάνεις το repository ιδιωτικό,
  μετράνε στα λεπτά του λογαριασμού σου, και τα macOS κοστίζουν πολύ περισσότερο.
  [Τρέχουσες τιμές](https://docs.github.com/billing/managing-billing-for-your-products/about-billing-for-github-actions).

Οι τιμές είναι του Δεκεμβρίου 2026 και μπορεί να αλλάξουν. Άδειες χρήσης τρίτων: `THIRD_PARTY_LICENSES.md`.
