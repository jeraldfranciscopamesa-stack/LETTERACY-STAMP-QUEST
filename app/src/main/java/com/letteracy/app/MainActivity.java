package com.letteracy.app;

import android.app.Activity;
import android.os.Bundle;
import java.io.File;
import java.io.FileWriter;
import org.mozilla.geckoview.GeckoRuntime;
import org.mozilla.geckoview.GeckoRuntimeSettings;
import org.mozilla.geckoview.GeckoSession;
import org.mozilla.geckoview.GeckoView;

public class MainActivity extends Activity {
    static final int PORT = 38417;
    private static GeckoRuntime runtime;
    private static AssetServer server;
    private GeckoSession session;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        if (server == null) {
            try {
                server = new AssetServer(this, PORT);
                server.start();
            } catch (Exception ignored) { }
        }

        GeckoView view = new GeckoView(this);
        setContentView(view);

        if (runtime == null) {
            String cfgPath = null;
            try {
                // Let the game's music start without a tap (autoplay allowed).
                File cfg = new File(getFilesDir(), "geckoview-config.yaml");
                FileWriter w = new FileWriter(cfg);
                w.write("prefs:\n"
                      + "  media.autoplay.default: 0\n"
                      + "  media.autoplay.blocking_policy: 0\n"
                      + "  media.autoplay.block-webaudio: false\n");
                w.close();
                cfgPath = cfg.getAbsolutePath();
            } catch (Exception ignored) { }
            GeckoRuntimeSettings.Builder b = new GeckoRuntimeSettings.Builder();
            if (cfgPath != null) b.configFilePath(cfgPath);
            runtime = GeckoRuntime.create(getApplicationContext(), b.build());
        }

        session = new GeckoSession();
        session.open(runtime);
        view.setSession(session);
        session.loadUri("http://127.0.0.1:" + PORT + "/index.html");
    }

    @Override
    protected void onDestroy() {
        if (session != null) session.close();
        super.onDestroy();
    }
}
