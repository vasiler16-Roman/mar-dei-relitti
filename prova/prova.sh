# apre l'app su un telefono simulato, controlla che il gioco compaia e scatta le schermate
set -e
P=com.mardeirelitti.gioco; E=prova/esito; mkdir -p $E
dice(){ echo "::notice title=$1::$2"; }
schermo(){ adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1 || true; adb shell cat /sdcard/u.xml 2>/dev/null | grep -oE '(text|content-desc)="[^"]+"' | sed -E 's/^[^"]+"|"$//g' | sort -u | tr '\n' '|' | cut -c1-400; }
fine(){ adb logcat -d > $E/registro.txt || true; dice chiusura "$(grep -E "FATAL EXCEPTION|Fatal signal|Process: $P|Killing.*$P|$P.*(has died|depends on|crash)|Render process|ANR in" $E/registro.txt | sed -E 's/^[0-9-]+ [0-9:.]+ +[0-9]+ +[0-9]+ //' | cut -c1-220 | head -14 | sed 's/%/%25/g' | tr '\n' '|')"; }
trap fine EXIT
adb shell settings put global hide_error_dialogs 1; adb install -r out/mar-dei-relitti-prova.apk
# appena acceso, il telefono simulato aggiorna e riavvia i servizi Google: si aspetta che lo stesso processo resti vivo per un minuto
V=0; for t in $(seq 30); do N=$(adb shell pidof com.google.android.gms.persistent || true); [ -n "$N" ] && [ "$N" = "$O" ] && V=$((V+1)) || V=0; O=$N; [ $V -ge 6 ] && break; sleep 10; done; adb logcat -c
adb shell am start -W -n $P/.MainActivity; sleep 30; adb exec-out screencap -p > $E/1_avvio.png
test -n "$(adb shell pidof $P)"
adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; sleep 7; adb exec-out screencap -p > $E/2_orizzontale.png; true
adb shell settings put system user_rotation 0; sleep 5
# entra come ospite e avvia una partita
tocca(){ for t in 1 2 3 4 5 6; do adb shell rm -f /sdcard/u.xml; adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1 || true; adb shell cat /sdcard/u.xml 2>/dev/null | grep -qi "$1" && break; sleep 4; done; B=$(adb shell cat /sdcard/u.xml 2>/dev/null | tr '>' '\n' | grep -iE "(text|content-desc)=\"[^\"]*$1" | head -1 | grep -oE 'bounds="[^"]+' | grep -oE '[0-9]+' | tr '\n' ' '); [ -n "$B" ] || { G="$G [$1 non trovato]"; return 0; }; set -- $B; adb shell input tap $((($1+$3)/2)) $((($2+$4)/2)); sleep 6; }
tocca "Ho letto"
tocca "Gioca come ospite"; adb exec-out screencap -p > $E/3_ospite.png; true
tocca "Salpa"; adb exec-out screencap -p > $E/4_partita.png; true
# video con premio (serve la voce accesa nel pannello)
adb shell pm clear $P >/dev/null; adb logcat -c; adb shell am start -W -n $P/.MainActivity >/dev/null; sleep 15
tocca "Ho letto"; tocca "Gioca come ospite"; sleep 10; dice consenso "$(schermo)"; adb exec-out screencap -p > $E/5_consenso.png
for t in 1 2 3 4 5; do adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1 || true
  B=$(adb shell cat /sdcard/u.xml 2>/dev/null | tr '>' '\n' | grep -E '(text|content-desc)="(Consent|Acconsento)"' | grep -oE 'bounds="[^"]+' | grep -oE '[0-9]+' | tr '\n' ' ' || true); [ -n "$B" ] || break; set -- $B
  X=$((($1+$3)/2)); Y=$((($2+$4)/2)); T="$T $X,$Y"; adb shell input swipe $X $Y $X $Y 120; sleep 5; done; dice premuto "$T"
tocca "Cantiere navale"; dice cantiere "$(schermo | cut -c1-200)"; adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1 || true
dice nodi "$(adb shell cat /sdcard/u.xml | tr '>' '\n' | grep -E '(text|content-desc)="Guarda' | sed -E 's/.*(text="[^"]*").*(bounds="[^"]*").*/\1 \2/' | tr '\n' '~')"
adb logcat -c; tocca 'Guarda"'
for t in 1 2 3 4 5 6; do adb exec-out screencap -p > $E/6_video_$t.png; V2="$V2 $(adb shell dumpsys activity activities | grep -m1 topResumedActivity | grep -oE '/[a-zA-Z0-9_.]+' | tr -d '\n')"; sleep 4; done; dice schermate "$V2"
adb logcat -d > $E/video.txt
dice pubblicita "$(grep -E 'AdMob, methodName|Capacitor/Console|LoadAdError|onRewarded|rror' $E/video.txt | grep -iE 'admob|console|ads|reward' | sed -E 's/^[0-9-]+ [0-9:.]+ +[0-9]+ +[0-9]+ //' | cut -c1-260 | head -14 | tr '\n' '~')"
test -n "$(adb shell pidof $P)"
adb logcat -d > $E/registro.txt
! grep -A2 "FATAL EXCEPTION" $E/registro.txt | grep -q "Process: $P"
