package qa.tts;
import android.app.Instrumentation; import android.os.Bundle; import android.speech.tts.*; import android.util.Log;
import java.io.*; import java.util.*; import java.util.concurrent.*;
public class Run extends Instrumentation {
  @Override public void onCreate(Bundle b) { super.onCreate(b); start(); }
  void p(String s) { Log.i("TTSQA", s); }
  @Override public void onStart() {
    try {
      CountDownLatch up = new CountDownLatch(1); int[] st = { -9 };
      TextToSpeech t = new TextToSpeech(getTargetContext(), r -> { st[0] = r; up.countDown(); });
      up.await(60, TimeUnit.SECONDS); p("init " + st[0] + " engine " + t.getDefaultEngine() + " engines " + t.getEngines());
      Map<String, Locale> tag = new HashMap<>(); tag.put("en", Locale.US); tag.put("zh", Locale.CHINA); tag.put("ko", Locale.KOREA);
      if (st[0] == 0) {
        for (Voice v : t.getVoices()) if (tag.containsValue(v.getLocale())) p("voice " + v.getName() + " net=" + v.isNetworkConnectionRequired() + " missing=" + v.getFeatures().contains("notInstalled"));
        BufferedReader in = new BufferedReader(new InputStreamReader(getTargetContext().getAssets().open("sentences.txt"), "UTF-8"));
        for (String l; (l = in.readLine()) != null; ) {
          String[] q = l.split("\\|", 3); int set = t.setLanguage(tag.get(q[1])); CountDownLatch d = new CountDownLatch(1); String[] how = { "TIMEOUT" };
          t.setOnUtteranceProgressListener(new UtteranceProgressListener() {
            public void onStart(String i) {} public void onDone(String i) { how[0] = "done"; d.countDown(); }
            public void onError(String i) { how[0] = "error"; d.countDown(); } public void onError(String i, int c) { how[0] = "error " + c; d.countDown(); } });
          File f = new File(getTargetContext().getFilesDir(), q[0] + ".wav"); t.synthesizeToFile(q[2], new Bundle(), f, q[0]); d.await(40, TimeUnit.SECONDS);
          p("said " + q[0] + " " + q[1] + " set=" + set + " " + (t.getVoice() == null ? "NO VOICE" : t.getVoice().getName()) + " " + how[0] + " bytes " + f.length());
        }
      }
    } catch (Throwable e) { p("FAIL " + Log.getStackTraceString(e)); }
    finish(0, new Bundle());
  }
}
