# Robomower GitHub Runner (Home Assistant add-on)

Lokalny dodatek dla Home Assistant OS. Runner łączy się wychodząco z GitHub Actions i wykonuje zadania skierowane na etykietę `ha-ota`. Dzięki `host_network: true` może dotrzeć do ESP32 w sieci lokalnej.

## Instalacja jako repozytorium dodatków

1. W Home Assistant otwórz **Ustawienia → Aplikacje → Sklep z aplikacjami**.
2. Otwórz menu ⋮ → **Repozytoria**.
3. Dodaj adres: `https://github.com/kris86k/Robomower-HA-Addons`.
4. Odśwież sklep i zainstaluj **Robomower GitHub Runner**.

## Rejestracja runnera

1. W repozytorium `kris86k/RobomowerRTK` przejdź do **Settings → Actions → Runners → New self-hosted runner**.
2. Wybierz Linux x64 i wygeneruj token rejestracyjny.
3. Wklej token w konfiguracji dodatku jako `registration_token`, zapisz i uruchom dodatek.
4. Gdy runner pojawi się w GitHub jako Online/Idle, usuń token z konfiguracji dodatku. Rejestracja pozostanie w `/data/actions-runner`.

## Ważne

- Dodatek jest przeznaczony dla HAOS amd64.
- Runner ma dostęp sieciowy do LAN, ale nie montuje socketu Dockera ani katalogów hosta.
- Nie uruchamiaj na nim workflow z niezaufanych pull requestów.
- OTA uruchamiaj ręcznie przez workflow **Robomower OTA deploy**.
- W repozytorium `kris86k/RobomowerRTK` dodaj sekrety: `WIFI_SSID`, `WIFI_PASSWORD`, `ROBOMOWER_ENCRYPTION_KEY`, `ROBOMOWER_IP`.
- `ROBOMOWER_ENCRYPTION_KEY` musi być identyczny z kluczem API aktualnego firmware ESPHome.
