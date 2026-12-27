mkdir -p out; adb root; sleep 5; adb wait-for-device
adb shell pm list packages | grep -i tts; adb shell settings get secure tts_default_synth
adb install android/o/a.apk
adb logcat -c; timeout 900 adb shell am instrument -w qa.tts/.Run; adb logcat -d -s TTSQA:I | tee out/log.txt
adb pull /data/data/qa.tts/files out/ || true; ls -la out out/files || true
