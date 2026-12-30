package com.trucosinpatron.voice;

import android.Manifest;
import android.app.Activity;
import android.content.pm.PackageManager;
import android.os.Build;
import android.view.View;
import android.view.ViewGroup;
import android.webkit.JavascriptInterface;
import android.webkit.PermissionRequest;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;

import androidx.annotation.NonNull;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;
import org.json.JSONObject;

import java.util.HashSet;
import java.util.Set;

public class TrucoVoice extends GodotPlugin {
    private static final int REQ_RECORD_AUDIO = 4421;

    private WebView webView;
    private boolean pageReady = false;
    private String pendingPid = "";
    private String bridgeJs = "";

    public TrucoVoice(Godot godot) {
        super(godot);
    }

    @NonNull
    @Override
    public String getPluginName() {
        return "TrucoVoice";
    }

    @NonNull
    @Override
    public Set<SignalInfo> getPluginSignals() {
        Set<SignalInfo> signals = new HashSet<>();
        signals.add(new SignalInfo("rtc_signal", String.class));
        signals.add(new SignalInfo("mic_state", Boolean.class));
        signals.add(new SignalInfo("status_msg", String.class));
        return signals;
    }

    private void ensureWebView(final String jsCode) {
        final Activity activity = getActivity();
        if (activity == null) return;
        activity.runOnUiThread(() -> {
            if (webView != null) return;
            webView = new WebView(activity);
            WebSettings ws = webView.getSettings();
            ws.setJavaScriptEnabled(true);
            ws.setDomStorageEnabled(true);
            ws.setMediaPlaybackRequiresUserGesture(false);
            ws.setAllowFileAccess(false);
            webView.setAlpha(0.0f);
            webView.setClickable(false);
            webView.setFocusable(false);
            webView.setVisibility(View.INVISIBLE);

            webView.addJavascriptInterface(new JsBridge(), "GodotVoice");

            webView.setWebChromeClient(new WebChromeClient() {
                @Override
                public void onPermissionRequest(final PermissionRequest request) {
                    activity.runOnUiThread(() -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                            request.grant(new String[]{PermissionRequest.RESOURCE_AUDIO_CAPTURE});
                        }
                    });
                }
            });

            webView.setWebViewClient(new WebViewClient() {
                @Override
                public void onPageFinished(WebView view, String url) {
                    pageReady = true;
                    if (pendingPid != null && !pendingPid.isEmpty()) {
                        String pid = pendingPid;
                        pendingPid = "";
                        runEnableJs(pid);
                    }
                }
            });

            FrameLayout.LayoutParams params = new FrameLayout.LayoutParams(1, 1);
            ViewGroup root = activity.findViewById(android.R.id.content);
            if (root != null) {
                root.addView(webView, params);
            }

            String html = "<!doctype html><html><head><meta charset='utf-8'></head><body>"
                    + "<script>" + (jsCode != null ? jsCode : "") + "</script>"
                    + "</body></html>";
            webView.loadDataWithBaseURL("https://trucosinpatron.local/", html, "text/html", "UTF-8", null);
        });
    }

    private boolean hasAudioPermission() {
        Activity activity = getActivity();
        if (activity == null) return false;
        return ContextCompat.checkSelfPermission(activity, Manifest.permission.RECORD_AUDIO)
                == PackageManager.PERMISSION_GRANTED;
    }

    private void runEnableJs(final String myPid) {
        Activity activity = getActivity();
        if (activity == null || webView == null) return;
        final String safePid = JSONObject.quote(myPid == null ? "" : myPid);
        activity.runOnUiThread(() ->
            webView.evaluateJavascript("window.__trucoVoice && window.__trucoVoice.enable(" + safePid + ");", null)
        );
    }

    @UsedByGodot
    public void startSession(String myPid, String jsCode) {
        this.bridgeJs = jsCode;
        ensureWebView(jsCode);
    }

    @UsedByGodot
    public void enableMic(String myPid) {
        Activity activity = getActivity();
        if (activity == null) return;
        if (!hasAudioPermission()) {
            pendingPid = myPid;
            ActivityCompat.requestPermissions(activity, new String[]{Manifest.permission.RECORD_AUDIO}, REQ_RECORD_AUDIO);
            emitSignal("status_msg", "Aceptá el permiso de micrófono");
            return;
        }
        ensureWebView(bridgeJs);
        if (pageReady) {
            runEnableJs(myPid);
        } else {
            pendingPid = myPid;
        }
    }

    @UsedByGodot
    public void muteMic() {
        Activity activity = getActivity();
        if (activity == null || webView == null) return;
        activity.runOnUiThread(() ->
            webView.evaluateJavascript("window.__trucoVoice && window.__trucoVoice.mute();", null)
        );
    }

    @UsedByGodot
    public void stopSession() {
        Activity activity = getActivity();
        if (activity == null || webView == null) return;
        activity.runOnUiThread(() -> {
            webView.evaluateJavascript("window.__trucoVoice && window.__trucoVoice.stop();", null);
            ViewGroup parent = (ViewGroup) webView.getParent();
            if (parent != null) parent.removeView(webView);
            webView.destroy();
            webView = null;
            pageReady = false;
        });
    }

    @UsedByGodot
    public void onSignal(String jsonStr) {
        Activity activity = getActivity();
        if (activity == null || webView == null) return;
        final String safeJson = JSONObject.quote(jsonStr == null ? "{}" : jsonStr);
        activity.runOnUiThread(() ->
            webView.evaluateJavascript(
                "window.__trucoVoice && window.__trucoVoice.onSignal(JSON.parse(" + safeJson + "));",
                null
            )
        );
    }

    @Override
    public void onMainRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        if (requestCode == REQ_RECORD_AUDIO) {
            boolean granted = grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED;
            if (granted) {
                emitSignal("status_msg", "Micrófono listo");
                if (pendingPid != null && !pendingPid.isEmpty()) {
                    String pid = pendingPid;
                    pendingPid = "";
                    ensureWebView(bridgeJs);
                    if (pageReady) {
                        runEnableJs(pid);
                    } else {
                        pendingPid = pid;
                    }
                }
            } else {
                emitSignal("mic_state", false);
                emitSignal("status_msg", "Permiso de micrófono denegado");
            }
        }
    }

    private class JsBridge {
        @JavascriptInterface
        public void emitSignal(String json) {
            TrucoVoice.this.emitSignal("rtc_signal", json);
        }

        @JavascriptInterface
        public void onMicState(boolean enabled) {
            TrucoVoice.this.emitSignal("mic_state", enabled);
        }

        @JavascriptInterface
        public void onStatus(String msg) {
            TrucoVoice.this.emitSignal("status_msg", msg);
        }
    }
}
