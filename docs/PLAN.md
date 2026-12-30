# Orbit app plan

Android first, iOS from the same code. Researched 28 December 2026.

## Decisions

| Area | Choice | Why |
| --- | --- | --- |
| Framework | Flutter 3.50.4, Dart 3.14 | Draws every pixel itself, so custom transitions look the same on Android and iOS. Impeller compiles shaders ahead of time, which removes first-run animation stutter. It is the default on Android 10+ and the only renderer on iOS. |
| Backend | The website's existing Firebase project | Same accounts, communities, events and chat on web and app. No second backend. |
| State | Riverpod | Current and widely used. `go_router` joins when shared links need to open a page. |
| Motion | `motor` springs plus our own card-to-page route | See Motion below. |
| Map | MapLibre + OpenFreeMap, own style | See Map below. |
| Font | Inter | Closest free match to the San Francisco type in the screenshots. Apple's font cannot be shipped on Android. |
| iOS builds | GitHub Actions or Codemagic | No Mac needed. See iOS below. |

React Native was the main alternative. It gets native iOS scrolling and maps for free, but this design is almost all custom surfaces and transitions, which is where Flutter is stronger.

## What the website does, and where it goes

| Website | App |
| --- | --- |
| Explore MUJ: events by date, category and trending | **Calendar** tab: week strip, day sheet, category chips |
| No map today | **Map** tab: photo pins on campus |
| Clubs and communities directory, LocaliTea, home feed | **Explore** tab |
| Search overlay | **Search** tab |
| Event page and registration | **Event** page: artwork, host, place, details, sticky action |
| Community page: posts, chat, members, QR code | **Club** page, using the venue layout: Events, Posts, Chat, About |
| Registration: details, slot and pass, payment proof, admin check | Step-by-step sheet, ending in a QR pass |
| Profile, joined clubs, settings, onboarding | Opened from the avatar, top right |
| LocaliTea: anonymous, gone in 48 hours, True or Cap | Its own full-screen space inside Explore |

Two changes from the screenshots, because Orbit is one campus:

- "0.6mi" becomes the place name, such as Main Ground. Orbit's spec removed distance on purpose.
- "Nearby, Portland" becomes "MUJ, Jaipur".

## Look

- Black shell. Content sits on a panel with large rounded bottom corners above a black tab bar.
- Warm cream background, white sheets and cards, near-black text, black for selected and primary.
- Event and club pages take their top gradient from the artwork's own colours.
- iOS-style continuous corners on thumbnails, cards and buttons.
- Orbit's own name, logo, icons and photos. The layout is the inspiration; Meta's branding and assets are not used.

## Motion

1. **Card to page.** The tapped row grows from where it is into the full page. Its thumbnail travels to become the centred artwork, and the corners morph on the way.
2. **Drag to close.** The page follows the finger, shrinks, and springs back into its row.
3. **Interruptible.** Every transition can be reversed halfway, keeping its speed.
4. **Small touches.** Press-down scale, light haptics, tab crossfades, week strip that snaps.
5. **Reduce Motion** is respected.
6. **Opening.** On a real start only: black, the logo is born from a point, breathes in, then you fly through its ring into the app. The fly-through follows the current X app; the burst from a dot follows Luma. Coming back from the background skips it.

`expandable_animation` does much of 1 and 2, but it is new, has almost no users, and we need the thumbnail to land in a specific place. We write this one route ourselves.

Target: no missed frames on a real mid-range phone in profile mode, at 120Hz where the screen supports it. Emulators cannot prove this.

## Map

| | Mapbox | MapLibre + OpenFreeMap |
| --- | --- | --- |
| Cost | Free to 25,000 monthly users, then about $4 per 1,000 | Free, no stated limit |
| Account or key | Needed | Not needed |
| Looks out of the box | Better, including 3D | Plain until styled |
| Custom styling | Mapbox Studio | Maputnik |
| Uptime promise | Commercial service | None on the free server |

**Choice: MapLibre + OpenFreeMap.** The map in the screenshots is flat and pastel, which a Maputnik style can match. OpenStreetMap already has about 180 buildings around the MUJ campus, with many blocks, grounds and gates named.

Mapbox would also be free at campus size, so cost alone does not decide it. If Orbit later wants 3D buildings, switching is reasonable. The map sits behind one widget so either can be used.

**Needed first:** events store their place as text only. The map needs a short list of campus venues with coordinates.

## iOS from Windows

- Codemagic: 500 free Mac build minutes a month for individuals.
- GitHub Actions: Mac runners are free for public repositories, and this one is public.
- An unsigned iOS build runs on every change from the start, so iOS never drifts.
- TestFlight and the App Store need an Apple Developer account, $99 a year.
- Before App Store review, check Apple's current rules on offering Sign in with Apple next to Google, in-app account deletion, and reporting and blocking for user posts. LocaliTea will get the closest look.

## Order of work

1. Design system, tab shell, Calendar, Event page, the card-to-page motion. Sample data. **Built.**
2. Club page, Explore, Search, and a Places tab that stands in for the map. **Built.**
3. Firebase: Google sign-in, live events and communities.
4. Registration, passes, chat, LocaliTea, profile.
5. Map, once venues have coordinates.
6. iOS signing and TestFlight.
