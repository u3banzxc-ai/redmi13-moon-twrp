# Флэш патченного Magisk образа (Redmi 13, moon)

Скрипт:
- проверяет, что образ — валидный Android boot image (`ANDROID!`);
- проверяет, что телефон в fastboot и загрузчик разблокирован;
- шьёт образ в `boot` активного слота (по умолчанию), с опцией `--both` — в оба слота;
- перезагружает в систему.

Использование (Linux, platform-tools в PATH или переменной `ADB_DIR`):

```bash
ADB_DIR=/tmp/opencode/pt/platform-tools ./scripts/flash-magisk-patched.sh magisk_patched-XXXXX.img
ADB_DIR=... ./scripts/flash-magisk-patched.sh magisk_patched-XXXXX.img --both
```

Откат: `fastboot flash boot stock-boot-OS3.0.304.0.WNTRUXM.img` (образ лежит в `dist/`;
старый `stock-boot-OS3.0.303.0.WNTRUXM.img` тоже сохранён).
