# Обновление дерева под новую прошивку HyperOS

Ниже — процедура, по которой дерево было обновлено с `OS3.0.303.0.WNTRUXM` на
`OS3.0.304.0.WNTRUXM`. Повторяй её для каждой новой версии HyperOS.

> Важно: бери прошивку **своего региона и версии**, которая стоит на телефоне.
> Recovery собирается под стоковое ядро из `boot.img` этой же прошивки.

## 0. Что понадобится

- полный OTA-пакет (`*-ota_full-*.zip`) или fastboot ROM (`*_images_*.tgz`);
- [payload-dumper-go](https://github.com/ssut/payload-dumper-go/releases);
- `magiskboot` из [Magisk](https://github.com/topjohnwu/Magisk/releases)
  (`lib/x86_64/libmagiskboot.so` в APK — это обычный ELF-бинарник);
- `fsck.erofs` из `erofs-utils` (`apt-get download erofs-utils && dpkg-deb -x ...`)
  или root для монтирования;
- ~15 ГБ свободного места.

## 1. Достать образы из OTA

Ссылки на официальные пакеты: https://mirom.ezbox.idv.tw/en/phone/moon/ или
https://xmfirmwareupdater.com/hyperos/moon/.

```bash
mkdir -p ~/moon-fw && cd ~/moon-fw
wget -c '<ссылка на *-ota_full-*.zip>'
md5sum *.zip                      # сверить с MD5 на сайте
unzip *.zip payload.bin payload_properties.txt
./payload-dumper-go -l payload.bin
./payload-dumper-go -p boot,vendor_boot,vendor_dlkm,vendor -o extracted payload.bin
```

На выходе: `extracted/boot.img`, `vendor_boot.img`, `vendor_dlkm.img`, `vendor.img`.

## 2. boot.img

Скопировать в `dist/` под именем с версией:

```bash
cp extracted/boot.img dist/stock-boot-OS<версия>.img
```

Он нужен для отката и для Magisk (`docs/magisk-root.md`).

## 3. vendor_boot: dtb и платформенные модули

```bash
PROJECT=/path/to/redmi13-moon-twrp
mkdir vb && cd vb && cp ../extracted/vendor_boot.img .
../magiskboot unpack -h vendor_boot.img     # rc=3 для vendor_boot — это нормально
# dtb -> в дерево
cp dtb "$PROJECT/device/xiaomi/moon/prebuilt/dtb.img"
# фрагменты vendor_ramdisk: ramdisk.cpio (platform), recovery.cpio, init_boot.cpio
mkdir rd && cd rd && ../../magiskboot cpio ../vendor_ramdisk/ramdisk.cpio extract
# весь lib/modules (модули + modules.load.recovery + modules.dep) -> в дерево
cp -a lib/modules "$PROJECT/device/xiaomi/moon/recovery/root/lib/modules"
```

После копирования dtb поправить `BOARD_DTB_SIZE` в `BoardConfig.mk`:

```bash
stat -c %s device/xiaomi/moon/prebuilt/dtb.img
```

Смещения (`BOARD_KERNEL_BASE`, `BOARD_RAMDISK_OFFSET`, `BOARD_TAGS_OFFSET`,
`BOARD_DTB_OFFSET`, page size, header size) обычно не меняются, но их стоит
сверить с заголовком vendor_boot:

```bash
python3 - <<'EOF'
import struct
d=open('vendor_boot.img','rb').read(4096)
ver,page=struct.unpack_from('<II',d,8)
kernel,ramdisk,vrsize=struct.unpack_from('<III',d,16)
tags,=struct.unpack_from('<I',d,2076)
hsz,dtbsz=struct.unpack_from('<II',d,2096)
dtb,=struct.unpack_from('<Q',d,2104)
print(hex(kernel),hex(ramdisk),hex(tags),hex(dtb),page,hsz,dtbsz,vrsize)
EOF
```

`kernel_addr = BOARD_KERNEL_BASE + BOARD_KERNEL_OFFSET` и т.д.

## 4. vendor_dlkm: touch-модули

`vendor_dlkm.img` — EROFS. Распаковать без root можно так:

```bash
apt-get download erofs-utils && dpkg-deb -x erofs-utils_*.deb toolroot
toolroot/usr/bin/fsck.erofs --extract=dlkm/vendor_dlkm extracted/vendor_dlkm.img
```

Посчитать замыкание зависимостей нужных модулей по `modules.dep` и скопировать их в
`device/xiaomi/moon/prebuilt/moon/modules/1.1/`:

```bash
python3 - <<'EOF'
import os, shutil
src='dlkm/vendor_dlkm/lib/modules'
dst='device/xiaomi/moon/prebuilt/moon/modules/1.1'
dep={}
for line in open(os.path.join(src,'modules.dep')):
    line=line.strip()
    if not line: continue
    k,_,v=line.partition(':')
    dep[os.path.basename(k)]=[os.path.basename(x) for x in v.split()]
seen=set(); stack=['focaltech_tp.ko','nt36672c_tp.ko','gt1151.ko','touch_boost.ko','mtk_ioctl_touch_boost.ko']
while stack:
    m=stack.pop()
    if m in seen: continue
    seen.add(m); stack += dep.get(m,[])
for f in os.listdir(dst):
    if f.endswith('.ko'): os.remove(os.path.join(dst,f))
for m in seen: shutil.copy2(os.path.join(src,m), os.path.join(dst,m))
print(len(seen),'modules')
EOF
```

Список имён держать синхронным в двух местах:

- `prebuilt/moon/modules.load.recovery`;
- `TW_LOAD_VENDOR_MODULES` в `BoardConfig.mk` (только «верхние» модули,
  зависимости `modprobe` подтянет по `modules.dep`).

## 5. vendor: firmware тача

```bash
fsck.erofs --extract=dlkm/vendor extracted/vendor.img
# для каждого файла из prebuilt/moon/firmware, который есть в dlkm/vendor/firmware:
#   обновить, если отличается
```

## 6. Проверка и сборка

```bash
# в дереве не должно остаться модулей со старым vermagic
for f in device/xiaomi/moon/prebuilt/moon/modules/1.1/*.ko; do
  strings "$f" | grep -m1 vermagic
done
# ожидаемо: vermagic совпадает с модулями из новой прошивки

git add -A && git commit -m "Update to OS<версия>"
```

Дальше — сборка в GitHub Actions (`README.md`) и прошивка `vendor_boot.img` с
обязательным откатом на стоковый образ.
