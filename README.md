# TDP028 Projekt - Unclear

En app för att spåra hur stor andel av Systembolagets sortiment du har provat

## Deploya

För att deploya appen behöver man skapa en app på firebase där man aktiverar authentication via mail. Sedan kan man deploya reglerna med
```bash
firebase deploy --only firestore:rules
```

## Docs
- [Appbeskrivning](./docs/appbeskrivning.md)
- [Konkurrensanalys](./docs/konkurrensanalys.pdf)
- [Wireframe-navigationsdiagram](./docs/wireframe.jpg)
- [Tekniskt PM](./docs/pm.pdf)
- [Veckoplanering](./docs/planering.pdf)
- [Halvtids-screencast](./docs/halvtids-screencast.webm)

## Poäng

Mål: 17 poäng
6 tekniska
6 entreprenöriella

### Tekniska
- 2p stora små skärmar
- 1p sensor gps
- 2p forms
- 1p routes
- 1p deep links
- 1p enkel inloggning
- 1p realtidsuppdatering
totalt: 9

### Entreprenöriella
- 2p firestore
- 2p sökfunktion
- 1p ux inställning
- 1p accessibility
- 2p openstreetmap
totalt: 8

### Summa
totalt: 17
