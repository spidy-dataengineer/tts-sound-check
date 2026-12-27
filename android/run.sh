mkdir -p out; adb root; sleep 5; adb wait-for-device
adb install android/o/a.apk; adb logcat -G 16M; adb logcat -c
date; timeout 6000 adb shell am instrument -w qa.tts/.Run; date
adb logcat -d -s TTSQA:I > out/log.txt; adb pull /data/data/qa.tts/files out/ >/dev/null; ls out/files | wc -l
