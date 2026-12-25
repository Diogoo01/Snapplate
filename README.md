# Snapplate

Aplicação Android, feita em Flutter, que transforma uma foto do frigorífico ou da despensa em
ideias de refeições. Identifica os ingredientes, sugere receitas adequadas ao
tempo e aos objetivos do utilizador e mostra as calorias por dose.
Sem desperdício, sem contas.

> **Estado:** primeiros ecrãs a funcionar com **dados de exemplo** (Fase 2). A foto ainda não é analisada.

## Documentação
- [Visão do produto](docs/vision.md)
- [Arquitetura](docs/architecture.md)
- [Decisões (ADR)](docs/decisions.md)
- [Roadmap](docs/roadmap.md)
- [Convenções](docs/conventions.md) · [Fluxo de trabalho](docs/workflow.md)
- [Spikes](docs/spikes/)

## Como correr
Precisas do [Flutter](https://docs.flutter.dev/get-started/install) 3.50.2.

```
cd app
flutter pub get
flutter run              # telemóvel ou emulador ligado
flutter run -d edge      # no browser (ou -d chrome)
```

Antes de cada PR:

```
dart format lib test
flutter analyze
flutter test
```
