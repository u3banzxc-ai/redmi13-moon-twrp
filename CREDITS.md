# Credits / источники

Дерево устройства собрано на основе публичных наработок сообщества:

- **jacksproject/recovery_xiaomi_moon** — база дерева (BoardConfig, prebuilt-модули
  `*.ko` с устройства, recovery.fstab, twrp.flags, init_moon, bootctrl, keymaster beanpod).
  https://github.com/jacksproject/recovery_xiaomi_moon
- **jacksproject/twrp_device_xiaomi_moon** — fstab/twrp.flags, bootctrl HAL.
  https://github.com/jacksproject/twrp_device_xiaomi_moon
- **devs-moon/device_xiaomi_moon-twrp** — сверка конфигурации (prebuilt kernel/dtb,
  recovery-as-boot вариант).
  https://github.com/devs-moon/device_xiaomi_moon-twrp
- **minimal-manifest-twrp/platform_manifest_twrp_aosp** (`twrp-12.1`) — манифест сборки.
  https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp
- **Team Win Recovery Project** — собственно TWRP. https://twrp.me
- **topjohnwu/Magisk** — root. https://github.com/topjohnwu/Magisk
- Проприетарные бинарники/модули в `device/xiaomi/moon/recovery/root` и
  `device/xiaomi/moon/prebuilt` — из стоковой прошивки Xiaomi для `moon`
  (обновлено из `OS3.0.304.0.WNTRUXM`: vendor_boot, vendor_dlkm, vendor); права
  принадлежат Xiaomi. Использовать только для личного устройства.

Изменения относительно исходных деревьев: исправлен путь `TW_LOAD_VENDOR_MODULES`,
`PRODUCT_RELEASE_NAME`, безопасное копирование `firmware`, переписан `recovery.fstab`,
переименован `TW_DEVICE_VERSION`, удалены ссылки на несуществующие ключи AVB.
