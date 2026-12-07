# TWRP для Redmi 13 / POCO M6 (codename `moon`)

Дерево устройства TWRP 12.1 для **Xiaomi Redmi 13 4G (moon)**, MT6768 / Helio G91 Ultra.
Recovery ставится в **`vendor_boot`** (A/B-устройство, отдельного раздела recovery нет),
ядро остаётся стоковым из `boot`.

Целевая прошивка: `Redmi/moon_ru/moon`, HyperOS 3 `OS3.0.304.0.WNTRUXM`,
Android 16, слот `_a`, загрузчик разблокирован (`verifiedbootstate=orange`).
На 304-й обновлены `dtb`, модули ядра, firmware и стоковый `boot.img` из официального
OTA-пакета; на железе эта версия дерева ещё не проверялась.

> Сборка **ещё не прогонялась** на железе: в этом окружении нет JDK/`repo` и ~80–100 ГБ
> под AOSP. Дерево собрано из публичных наработок (см. `CREDITS.md`) и приведено к
> состоянию, пригодному для сборки. Первый запуск — всегда с откатом на сток.

## Что где

```
device/xiaomi/moon/       дерево устройства (BoardConfig, recovery.fstab, twrp.flags, модули .ko)
scripts/install-deps.sh   зависимости сборки (Ubuntu/Debian, нужен sudo)
scripts/sync.sh           repo init/sync TWRP 12.1 + копирование дерева
scripts/build.sh          сборка: mka vendorbootimage → dist/vendor_boot.img
scripts/check-device-tree.sh  статическая проверка дерева (dtb, модули, vermagic)
.github/workflows/        сборка в GitHub Actions (без локальных 100 ГБ)
docs/magisk-root.md       как ставить Magisk (в boot, не в vendor_boot)
docs/update-from-firmware.md  как обновить дерево из нового OTA/fastboot ROM
scripts/flash-magisk-patched.sh  прошивка патченного boot.img
```

## Сборка в облаке (рекомендуется)

1. Создай пустой репозиторий на GitHub и залей туда этот проект:
   ```bash
   git init && git add . && git commit -m "TWRP device tree for moon"
   git remote add origin git@github.com:<ты>/<репо>.git && git push -u origin main
   ```
2. Actions → **Build TWRP (moon)** → *Run workflow*.
3. Через ~1–2 часа скачай артефакт `twrp-moon` (внутри `vendor_boot.img`).

## Локальная сборка

Нужно: Linux x86_64, ~100 ГБ диска, 16 ГБ RAM (+ swap), JDK 11.

```bash
sudo bash scripts/install-deps.sh
./scripts/sync.sh      # ~25–35 ГБ, долго
./scripts/build.sh     # результат в dist/
```

## Прошивка

```bash
adb reboot bootloader
fastboot devices
fastboot flash vendor_boot dist/vendor_boot.img
fastboot reboot
```

Дальше — выключить телефон и зажать **Vol+ / Vol− + Power** (как обычно входишь в рекавери).
TWRP должна подняться с тачем и экраном.

Откат (обязательно держи стоковый образ):

```bash
# images/vendor_boot.img из fastboot-прошивки твоей версии
fastboot flash vendor_boot vendor_boot_stock.img
```

Если после прошивки бутлуп/чёрный экран — верни стоковый `vendor_boot`, устройство
загрузится как раньше.

## Важные ограничения

- **Тач/экран** работают за счёт модулей из стоковой прошивки. В
  `prebuilt/moon/modules/1.1/` лежат touch-модули и их зависимости из `vendor_dlkm`
  304-й, в `recovery/root/lib/modules/` — весь набор модулей из платформенного
  vendor_boot-ramdisk (дисплей, UFS, USB, зарядка и т.д.), а firmware тача обновлён из
  `vendor`. Если у тебя другая версия HyperOS/регион — вытащи образы из своей
  fastboot/OTA-прошивки и повтори извлечение (см. `docs/update-from-firmware.md`).
- **Дешифровка `/data` выключена** (`TW_INCLUDE_CRYPTO := false`): внутренняя память
  не смонтируется, пока не отформатируешь data. Включать FBE на MTK/beanpod — отдельная
  большая работа (нужны keymaster-блобы из `vendor`).
- Ядро не собирается (`TARGET_NO_KERNEL := true`), берётся из стокового `boot`.
- `androidboot.selinux=permissive` — TWRP грузится в permissive.

## Magisk (root)

Magisk ставится в **`boot`**, а не в `vendor_boot` — с TWRP они не конфликтуют.
Порядок и скрипт: `docs/magisk-root.md`, `scripts/flash-magisk-patched.sh`.

## Credits

См. `CREDITS.md`. Дерево — производная от публичных TWRP-деревьев для `moon`
(jacksproject, devs-moon) и TWRP minimal manifest.
