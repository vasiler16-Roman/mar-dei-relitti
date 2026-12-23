# apre l'app su un telefono simulato, controlla che il gioco compaia e scatta le schermate
set -e
P=com.mardeirelitti.gioco; E=prova/esito; mkdir -p $E
dice(){ echo "::notice title=$1::$2"; }
schermo(){ adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1 || true; adb shell cat /sdcard/u.xml 2>/dev/null | grep -oE '(text|content-desc)="[^"]+"' | sed -E 's/^[^"]+"|"$//g' | sort -u | tr '\n' '|' | cut -c1-400; }
fine(){ adb logcat -d > $E/registro.txt || true; dice chiusura "$(grep -E "FATAL EXCEPTION|Fatal signal|Process: $P|Killing.*$P|$P.*(has died|depends on|crash)|Render process|ANR in" $E/registro.txt | sed -E 's/^[0-9-]+ [0-9:.]+ +[0-9]+ +[0-9]+ //' | cut -c1-220 | head -14 | sed 's/%/%25/g' | tr '\n' '|')"; }
trap fine EXIT
A=$(ls $ANDROID_HOME/build-tools/*/aapt2 | tail -1)
dice pacchetto "$($A dump badging out/mar-dei-relitti-prova.apk | grep -E "^package|targetSdk|uses-permission:" | sed -E "s/uses-permission: name=//;s/platformBuild.*//" | tr '\n' ' ')"
adb install -r out/mar-dei-relitti-prova.apk; adb logcat -c
adb shell am start -W -n $P/.MainActivity; sleep 30; adb exec-out screencap -p > $E/1_avvio.png; dice avvio "$(schermo)"
test -n "$(adb shell pidof $P)"
adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; sleep 7; adb exec-out screencap -p > $E/2_orizzontale.png; dice orizzontale "$(schermo)"
adb shell settings put system user_rotation 0; sleep 5
# entra come ospite e avvia una partita
tocca(){ adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; B=$(adb shell cat /sdcard/u.xml | tr '>' '\n' | grep -iE "(text|content-desc)=\"[^\"]*$1" | head -1 | grep -oE 'bounds="[^"]+' | grep -oE '[0-9]+' | tr '\n' ' '); [ -n "$B" ] || { dice "tasto $1" "non trovato"; return 0; }; set -- $B; adb shell input tap $((($1+$3)/2)) $((($2+$4)/2)); sleep 6; }
dice verticale "pid $(adb shell pidof $P) $(schermo | cut -c1-120)"
tocca "Ho letto"; dice letto "pid $(adb shell pidof $P)"
tocca "Gioca come ospite"; adb exec-out screencap -p > $E/3_ospite.png; dice ospite "$(schermo)"
tocca "Salpa"; adb exec-out screencap -p > $E/4_partita.png; dice partita "$(schermo)"
# otto aperture da zero: nessuna deve chiudersi da sola
G=""; for n in 1 2 3 4 5 6 7 8; do
  adb shell pm clear $P >/dev/null; adb shell am start -W -n $P/.MainActivity >/dev/null; sleep 14; I=$(adb shell pidof $P || true)
  [ $((n%2)) = 0 ] && tocca "Ho letto"
  tocca "Gioca come ospite"; tocca "Salpa"; F=$(adb shell pidof $P || true); [ -n "$I" ] && [ "$I" = "$F" ] && G="$G ok" || G="$G $n:$I>$F"
done; dice aperture "$G"; case "$G" in *:*) exit 1;; esac
test -n "$(adb shell pidof $P)"; dice attiva si
adb logcat -d > $E/registro.txt; dice errori "$(grep -E 'FATAL EXCEPTION|Uncaught|Capacitor/Console.*Error' $E/registro.txt | cut -c1-200 | head -4 | tr '\n' '|')"
! grep -q "FATAL EXCEPTION" $E/registro.txt
