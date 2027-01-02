# Flit: zasady pracy dla agentów

Flit (dawniej MOST) przesyła pliki i tekst między Windows, Androidem i Linuksem w sieci lokalnej, z szyfrowaniem. Bez kont, chmury, reklam i telemetrii. Wersje rozwojowe. Strona projektu jest w osobnym repozytorium, [Flit-Website](https://github.com/3mmajestic/Flit-Website).

Te zasady obowiązują każdego agenta, który zmienia to repozytorium. Do właściciela pisz po polsku, krótko i konkretnie.

## Zgoda właściciela

- Bez jego wyraźnej zgody: żadnego merge, publikacji wersji ani zmian na `main`.
- **Merge do `main` z podbitą wersją publikuje wydanie**. CI nie usuwa starych wydań. W prośbie o zgodę napisz wprost, co merge uruchomi.
- Przed kodem przedstaw plan i uzyskaj zgodę: szyfrowanie, protokół, aktualizator, klucze (także `updatePublicKey`), `.github/workflows`, duże zmiany architektury, nowe platformy.
- iOS i instalator Windows tylko na prośbę właściciela.

## Przebieg zadania

1. Gałąź `claude/<temat>` albo `codex/<temat>` od aktualnego `main`, zmiany przez Pull Request.
2. `shared/` zmienia jeden agent naraz. Ogłoś drugiemu start i koniec.
3. Opis PR: co, dlaczego, jak sprawdzone, czego nie sprawdzono, co uruchomi merge.
4. PR sprawdza drugi agent, najwyżej dwie rundy uwag. Spór rozstrzyga właściciel.
5. Nie ogłaszaj sukcesu przed zielonymi testami. Mów wprost, czego nie sprawdzono na prawdziwych urządzeniach.
6. Każdą zmianę w aplikacji opisz na stronie, dopiero po udanym wydaniu i sprawdzeniu jego plików.

## Podział

| Obszar | Prowadzi | Sprawdza |
| --- | --- | --- |
| `shared/`, `android/` | Claude Code | Codex |
| `linux/`, `windows/app/lib/linux.dart` | Claude Code | Codex |
| `ios/` (prototyp) | Claude Code | Codex |
| `windows/`, strona | Codex | Claude Code |

Obaj są równorzędni. Podział nie wyklucza wspólnego rozwiązywania problemów.

## Nigdy

- Nie usuwaj zabezpieczeń dla wydajności.
- Nie proś o hasła, tokeny ani klucze i nie dodawaj ich do repozytorium. Jest publiczne.
- Nie dodawaj obowiązkowych kont, chmury, reklam ani telemetrii.
- Historia aplikacji nie przechowuje kopii plików.
- Nie konwertuj wysyłanych obrazów i nie zmieniaj rozszerzeń.
- Nie pokazuj syntetycznych benchmarków. Nie twórz ogromnych plików testowych (np. 100 GB).
- Nie korzystaj z prywatnych plików właściciela ani z jego innych projektów.
- Nie kasuj ręcznie starych repozytoriów ani wydań.

## Nazwy MOST zostają

Zależą od nich aktualizacje i łączność z zainstalowanymi wersjami. Nie zmieniaj:

- `pl.majestic.most`, `most.exe` i ProductName w zasobach Windows,
- tekstów protokołu (`MOST…`, `most://`, `most-discovery-1`, `transfer-v1`, `identity-v3`) i portów 45873 i 45874,
- folderów `MOST-xxxx`, plików `.most-part`, `%LOCALAPPDATA%\MOST\update` i kluczy ustawień,
- tagów i nazw plików wydań,
- klucza podpisu i `updatePublicKey`.

Repozytoria nazywają się od 30.12.2026 `Flit` i `Flit-Website` (decyzja właściciela). Aktualizatory porównują dokładny adres plików (`updateDownloads`), więc każda następna zmiana nazwy znów odcięłaby zainstalowane wersje. Nie zakładaj repozytoriów o starych nazwach `MOST-Project` i `MOST-Website`: przestałyby działać przekierowania ze starych linków.

Nowe pola protokołu są opcjonalne i ogłaszane flagą. Starsza wersja nie może dostać komunikatu, którego nie zna.

## Kod

- Flutter 3.32.8, Java 17. `flutter analyze` nie przechodzi także przy „info”.
- Prawie wszystkie pliki w `shared/lib` to `part of 'main.dart'` obu aplikacji.
- Analiza i testy na wszystkich platformach, których dotyczy zmiana. Dla `shared/` zawsze Windows, Android i Linux, a przy wpływie na iOS także iOS.
- Linux to `windows/app/lib` z oknem z `linux/app/runner`: zmiana w `windows/app/lib` zmienia też wersję na Linuksa. Rzeczy tylko dla Linuksa są w `linux.dart`, za `linuxApp`.
- Windows buduje się tylko na Windows (Visual Studio C++ i NASM) albo w `windows.yml`. `setup.ps1` dostosowuje szablon Fluttera, `smoke.ps1` sprawdza start i jedną instancję.
- Biblioteki Darta mają dokładne wersje i sumy kontrolne w `android/app/pubspec.lock` i `windows/app/pubspec.lock` (Windows i Linux). Build używa `flutter pub get --enforce-lockfile` i staje przy każdej różnicy. Aktualizacja biblioteki to osobny PR: zmień `app/pubspec.yaml`, przygotuj od nowa `generated/` według README (kopiuje `pubspec.yaml` i `pubspec.lock` z `app/`), uruchom tam `flutter pub get` bez `--enforce-lockfile`, skopiuj nowy `pubspec.lock` do `app/` i opisz zmienione wersje. iOS nie ma jeszcze takiej listy.
- Projekty Fluttera powstają w CI. W repozytorium jest tylko własny kod; `generated/` nie commituj.
- Statusy w kodzie są po polsku, a `shared/lib/messages.dart` je tłumaczy. Pozostałe teksty podaje się od razu w obu językach: `t('po polsku', 'in English')`.
- Wygląd: GUI 3.0. Przy zmianach wizualnych pokaż zrzuty ekranu, jeśli się da.

## Wersje

| Co | Gdzie |
| --- | --- |
| Windows | `appVersion` i `appBuild` w `windows/app/lib/main.dart` |
| Android | `appVersion` w `android/app/lib/main.dart` oraz `version: x.y.z-beta+N` w `android/app/pubspec.yaml` |
| Linux | `linuxVersion` i `linuxBuild` w `windows/app/lib/linux.dart` |
| Opisy | `news.dart` obu aplikacji, `linuxChangelog` w `linux.dart`, `windows/CHANGELOG.md`, `linux/CHANGELOG.md`, README po polsku i angielsku |

Numer wersji jest wspólny dla Windows, Androida i Linuksa, a numer build każda platforma ma swój i zawsze rośnie. Dopisek po numerze to same małe litery i cyfry bez kropki (`-beta`, `-beta2`), bo innego aktualizatory nie rozpoznają. Istniejące wydanie nie jest nadpisywane.

## CI

- `check.yml`: analiza i testy obu aplikacji po pushu na gałąź, tylko przy zmianach w `android/`, `windows/`, `shared/` lub w nim samym. `[snap]` w opisie commita dodaje zrzuty ekranu do logu.
- `windows.yml` i `android.yml`: pełny build po zmianach na `main` w folderze danej platformy, w `shared/` lub w samym workflow. Publikują tylko podpisaną paczkę z nowym tagiem, jako pre-release. Starych wydań nie kasują.
- `ios.yml`: analiza, testy w symulatorze i niepodpisana paczka prototypu po pushu na gałąź `claude/ios-…` albo ręcznie. Nic nie publikuje i nie używa kluczy. Gdy GitHub nie ma wolnego Maca, te same kroki robi `codemagic.yaml` na codemagic.io, tylko ręcznie. Zmieniaj oba pliki razem.
- `linux.yml`: build, testy i instalacja paczki na pięciu systemach po pushu na każdą gałąź. Klucz podpisu widzi tylko zadanie `publish` na `main`.
- Uruchomione ręcznie z gałęzi `windows.yml` i `android.yml` nie publikują, ale mają dostęp do kluczy podpisu.
- Akcje są przypięte do commitów, z `persist-credentials: false`. Tak zostaw.
- Nie włączaj własnego runnera, bo repozytorium jest publiczne.
