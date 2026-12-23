# apre l'app su un telefono simulato, controlla che il gioco compaia e scatta le schermate
set -e
P=com.mardeirelitti.gioco; E=prova/esito; mkdir -p $E
dice(){ echo "::notice title=$1::$2"; }
schermo(){ adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1 || true; adb shell cat /sdcard/u.xml 2>/dev/null | grep -oE '(text|content-desc)="[^"]+"' | sed -E 's/^[^"]+"|"$//g' | sort -u | tr '\n' '|' | cut -c1-600; }
A=$(ls $ANDROID_HOME/build-tools/*/aapt2 | tail -1)
dice pacchetto "$($A dump badging out/mar-dei-relitti-prova.apk | grep -E "^package|targetSdk|uses-permission:" | sed -E "s/uses-permission: name=//;s/platformBuild.*//" | tr '\n' ' ')"
adb install -r out/mar-dei-relitti-prova.apk; adb logcat -c
adb shell am start -W -n $P/.MainActivity; sleep 30; adb exec-out screencap -p > $E/1_avvio.png; dice avvio "$(schermo)"
test -n "$(adb shell pidof $P)"
adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; sleep 7; adb exec-out screencap -p > $E/2_orizzontale.png; dice orizzontale "$(schermo)"
adb shell settings put system user_rotation 0; sleep 5
# entra come ospite e avvia una partita
tocca(){ adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; B=$(adb shell cat /sdcard/u.xml | tr '>' '\n' | grep -iE "(text|content-desc)=\"[^\"]*$1" | head -1 | grep -oE 'bounds="[^"]+' | grep -oE '[0-9]+' | tr '\n' ' '); [ -n "$B" ] || { dice "tasto $1" "non trovato"; return 0; }; set -- $B; adb shell input tap $((($1+$3)/2)) $((($2+$4)/2)); sleep 6; }
tocca "Gioca come ospite"; adb exec-out screencap -p > $E/3_ospite.png; dice ospite "$(schermo)"
tocca "Salpa"; adb exec-out screencap -p > $E/4_partita.png; dice partita "$(schermo)"
test -n "$(adb shell pidof $P)"; dice attiva si
adb logcat -d > $E/registro.txt; dice errori "$(grep -E 'FATAL EXCEPTION|Uncaught|Capacitor/Console.*Error' $E/registro.txt | cut -c1-200 | head -4 | tr '\n' '|')"
! grep -q "FATAL EXCEPTION" $E/registro.txt
