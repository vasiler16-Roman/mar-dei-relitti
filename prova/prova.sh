# apre l'app su un telefono simulato e scatta le schermate
P=com.mardeirelitti.gioco; E=prova/esito; mkdir -p $E
adb install -r out/mar-dei-relitti-prova.apk && adb logcat -c
adb shell am start -W -n $P/.MainActivity; sleep 25; adb exec-out screencap -p > $E/1_avvio.png
adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; sleep 6; adb exec-out screencap -p > $E/2_orizzontale.png
adb shell settings put system user_rotation 0; sleep 4; adb shell input keyevent 4; sleep 2; adb exec-out screencap -p > $E/3_indietro.png
adb logcat -d > $E/registro.txt; adb shell pidof $P > $E/attiva.txt; ! grep -q "FATAL EXCEPTION" $E/registro.txt
