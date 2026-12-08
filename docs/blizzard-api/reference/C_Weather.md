---
title: Ref API - C_Weather
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `WeatherScript` (namespace `C_Weather`) : 1 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

Cloudy, with a chance of documentation.

## Fonctions

### `C_Weather.GetCurrentWeather() -> info`
- Statut : **verifie en jeu : present**
- Role : C_Weather the outlook is favorable.
- Retours : info: WeatherInfo

## Evenements

### `WEATHER_CHANGED`
- Role : The weather has taken a turn.
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `WeatherInfo` (Structure)
- Champs : type: WeatherType = Clear; intensity: number

