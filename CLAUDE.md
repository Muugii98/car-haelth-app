# CLAUDE.md

Flutter app (`car_health`, Car Health). Structure mirrors `../fat-app`.

## Commands

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

## Layout under `lib/`
- `core/constants/` — values (`baseUrl`, colors `C`), theme, `roles.dart`, car catalog, global controller getters
- `core/controllers/` — GetX controllers by feature; `garage/car_service.dart` is the permanent shared car list
- `core/models/` — data models (`id_equality.dart` mixin for == by id)
- `core/utils/` — `network_util.dart` (Dio, Bearer token, 401 hook; no error dialogs), api cache, dialogs (`showResultDialog`, `confirmDialog`, loading), route guard, json/money/time helpers, image pick, upload
- `ui/views/` — screens by feature; `home-menu/` tab pages, `component/` shared widgets (`AppSheet`, `BottomActionBar`, `MissingArgsView`…), `init.dart` splash/entry
- `ui/skeletons/` — loading skeletons (`SkShimmer`, `SkBlock`)
- `router.dart` (routes + `RouteAccess` per route), `app.dart`, `main.dart`

## Rules
- Data comes from the real backend (`baseUrl` in `values.dart`); there is no mock data.
- `lib/core` must not import `lib/ui`.
- UI text and code comments are in Mongolian.
- Payment / top-up section is intentionally disabled (`TODO(top-up)`); don't re-enable without being asked.
