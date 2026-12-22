# spike-s13 — Flutter com App Check

App descartável do spike S13 ([#26](https://github.com/Diogoo01/Snapplate/issues/26)).
Conclusões em [docs/spikes/013-flutter-app-check.md](../docs/spikes/013-flutter-app-check.md).
Não é mantida. O botão "Câmara na app" é do spike S6
([#9](https://github.com/Diogoo01/Snapplate/issues/9)), para comparar os plugins
`camera` e `image_picker`.

No browser (dados de exemplo, sem Firebase):
```powershell
cd spike-s13
flutter run -d edge
```

No Android é preciso o `google-services.json` do projeto Firebase em
`android/app/` (fora do git, ADR-012) e um debug token registado no App Check:
```powershell
cd spike-s13
flutter run
```
