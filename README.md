# Orbit

Events, clubs and people at Manipal University Jaipur. The mobile app for
[orbitcommunity.in](https://www.orbitcommunity.in/), built with Flutter for
Android and iOS.

The app currently runs on sample events. See [docs/PLAN.md](docs/PLAN.md) for
decisions and the order of work.

## Versions

| Branch | What it is |
| --- | --- |
| `main` | Orbit, the original design. Work happens here. |
| `orbit-alt` | Orbit Alt: ink, paper and volt colours, with dark and light modes. |
| `orbit-rect` | Orbit Rect: the original with squarer, softened corners. |

Each has its own app id, so all three can be installed side by side.

## Run it

Needs Flutter 3.50.4, JDK 17 and the Android SDK.

```
flutter pub get
flutter run
flutter test
```

## Where things are

| Folder | What it holds |
| --- | --- |
| `lib/motion` | Card-to-page flight, drag to close, press feedback |
| `lib/theme` | Colours, type, corner sizes and spacing |
| `lib/widgets` | Rows, cards, chips, menus, the shared detail page |
| `lib/screens` | One file per screen |
| `lib/data` | Models, sample content and app state |

The Inter font is used under the SIL Open Font License, in `assets/fonts/OFL.txt`.
