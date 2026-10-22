# CLAUDE.md

Flutter app (`car_health`, Авто сэлбэг). Structure mirrors `../fat-app`.

## Commands

```bash
flutter pub get
flutter run
flutter analyze
```

## Layout under `lib/`
- `core/constants/` — values, theme, mock data, global controller getters
- `core/controllers/` — GetX controllers by feature
- `core/models/` — data models
- `core/utils/` — api service, helpers
- `ui/views/` — screens by feature; `home-menu/` tab pages, `component/` shared widgets, `init.dart` splash/entry
- `router.dart`, `app.dart`, `main.dart`

Data is mock (`core/constants/mock_data.dart`); no backend connected.
