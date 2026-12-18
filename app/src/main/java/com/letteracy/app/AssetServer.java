package com.letteracy.app;

import android.content.Context;
import fi.iki.elonen.NanoHTTPD;
import java.io.InputStream;

/** Tiny local web server: serves assets/www on http://127.0.0.1:PORT so the game works 100% offline
 *  and keeps a stable origin (so saved progress in localStorage survives restarts). */
public class AssetServer extends NanoHTTPD {
    private final Context ctx;

    public AssetServer(Context ctx, int port) {
        super("127.0.0.1", port);
        this.ctx = ctx.getApplicationContext();
    }

    private static String mime(String p) {
        p = p.toLowerCase();
        if (p.endsWith(".html")) return "text/html; charset=utf-8";
        if (p.endsWith(".css")) return "text/css; charset=utf-8";
        if (p.endsWith(".js")) return "application/javascript; charset=utf-8";
        if (p.endsWith(".json") || p.endsWith(".webmanifest")) return "application/json; charset=utf-8";
        if (p.endsWith(".woff2")) return "font/woff2";
        if (p.endsWith(".woff")) return "font/woff";
        if (p.endsWith(".ttf")) return "font/ttf";
        if (p.endsWith(".png")) return "image/png";
        if (p.endsWith(".jpg") || p.endsWith(".jpeg")) return "image/jpeg";
        if (p.endsWith(".svg")) return "image/svg+xml";
        if (p.endsWith(".mp3")) return "audio/mpeg";
        if (p.endsWith(".ogg")) return "audio/ogg";
        if (p.endsWith(".wav")) return "audio/wav";
        return "application/octet-stream";
    }

    @Override
    public Response serve(IHTTPSession session) {
        String path = session.getUri();
        if (path == null || path.equals("/") || path.isEmpty()) path = "/index.html";
        if (path.contains("..")) return newFixedLengthResponse(Response.Status.FORBIDDEN, "text/plain", "no");
        try {
            InputStream in = ctx.getAssets().open("www" + path);
            return newChunkedResponse(Response.Status.OK, mime(path), in);
        } catch (Exception e) {
            return newFixedLengthResponse(Response.Status.NOT_FOUND, "text/plain", "404");
        }
    }
}
