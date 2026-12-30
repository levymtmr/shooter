package com.levymtmr.shooter;

import android.app.*;
import android.content.*;
import android.content.pm.*;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import java.io.*;
import java.util.Arrays;
import java.util.concurrent.Executors;
import java.util.concurrent.ExecutorService;
import org.json.JSONObject;

public final class Updater {
    private static final ExecutorService JOBS = Executors.newSingleThreadExecutor();
    private static UpdatePanel visible;
    private final Activity activity;
    private final File apk;
    private final SharedPreferences prefs;
    private final PackageManager pm;
    private final String pkg;
    private final UpdatePanel dialog;
    private volatile boolean closed;
    private int lastPercent = -1;
    private long lastBytes;

    public static void launch(Activity activity, boolean english) {
        activity.runOnUiThread(() -> {
            if (activity.isDestroyed() || activity.isFinishing()) return;
            if (visible != null && visible.isShowing()) return;
            new Updater(activity, english).check();
        });
    }

    private final boolean english;

    private String ui(String pt, String en) {
        return english ? en : pt;
    }

    private Updater(Activity a, boolean english) {
        this.english = english;
        activity = a;
        pkg = a.getPackageName();
        pm = a.getPackageManager();
        prefs = a.getSharedPreferences("updater", Context.MODE_PRIVATE);
        apk = new File(a.getFilesDir(), "shooter-update.apk");
        dialog = new UpdatePanel(a, english);
        dialog.setOnDismissListener(d -> {
            closed = true;
            if (visible == dialog) visible = null;
        });
        visible = dialog;
        dialog.show();
    }

    private void show(String text, String button, Runnable action) {
        show(text, button, action, -2);
    }

    private void show(String text, String button, Runnable action, int percent) {
        activity.runOnUiThread(() -> {
            if (closed || activity.isFinishing() || activity.isDestroyed()) return;
            dialog.render(text, button, action, percent);
        });
    }

    private void check() {
        show(ui("Consultando a versão publicada…", "Checking for updates…"), "", null, -1);
        JOBS.execute(() -> {
            try {
                PackageInfo self = pm.getPackageInfo(pkg, 0);
                if (apk.exists()) {
                    try {
                        JSONObject cached = new JSONObject(prefs.getString("ready", ""));
                        validate(apk, cached);
                        ready(cached);
                        return;
                    } catch (Exception obsolete) { clear(); }
                }
                JSONObject info = new JSONObject(ReleaseFiles.manifest());
                String version = info.getString("version");
                ReleaseFiles.folder(version);
                if (info.getLong("code") <= code(self)) {
                    show(ui("Você já está na versão mais recente (", "You already have the latest version (") + self.versionName + ").", "", null);
                    return;
                }
                show(ui("Versão instalada  ", "Installed version  ") + self.versionName + ui("\nNova versão  ", "\nNew version  ") + version +
                     ui("\n\nO jogo baixa e verifica o APK. O Android pede sua confirmação antes de instalar.", "\n\nThe game will download and verify the APK. Android will ask for confirmation before installing."),
                     ui("Baixar", "Download"), () -> fetch(info));
            } catch (Exception e) {
                show(ui("Não foi possível consultar o GitHub. Verifique sua conexão.", "Could not reach GitHub. Check your connection."), ui("Tentar de novo", "Retry"), this::check);
            }
        });
    }

    private void fetch(JSONObject info) {
        show(ui("Preparando download…", "Preparing download…"), "", null, -1);
        lastPercent = -1;
        lastBytes = 0;
        JOBS.execute(() -> {
            File part = new File(activity.getFilesDir(), "shooter-part.apk");
            try {
                String version = info.getString("version");
                info.put("sha256", ReleaseFiles.checksum(version));
                ReleaseFiles.download(version, part, (bytes,total) -> {
                    if (closed) throw new InterruptedIOException();
                    int percent = total > 0 ? (int)(bytes * 100 / total) : -1;
                    if (percent == lastPercent && bytes - lastBytes < 524288) return;
                    lastBytes = bytes;
                    lastPercent = percent;
                    String amount = String.format(java.util.Locale.forLanguageTag("pt-BR"),
                        "%.1f", bytes / 1048576.0);
                    show(ui("Baixando a versão ", "Downloading version ") + version + (percent < 0 ? "" : "   ·   " + percent + "%") +
                        "\n" + amount + ui(" MB recebidos", " MB received"), "", null, percent);
                });
                show(ui("Verificando integridade e assinatura…", "Verifying file integrity and signature…"), "", null, -1);
                validate(part, info);
                if (closed) return;
                if (!part.renameTo(apk)) throw new IOException();
                prefs.edit().putString("ready", info.toString()).commit();
                ready(info);
            } catch (SecurityException e) {
                show(ui("APK recusado. A integridade, a versão ou a assinatura não confere.", "APK rejected. The checksum, version or signature did not match."), ui("Consultar", "Check"), this::check);
            } catch (Exception e) {
                show(ui("Download incompleto. Confira a conexão e o espaço disponível.", "Download incomplete. Check your connection and free storage."), ui("Tentar de novo", "Retry"), this::check);
            } finally { part.delete(); }
        });
    }

    private static long code(PackageInfo p) {
        return Build.VERSION.SDK_INT >= 28 ? p.getLongVersionCode() : p.versionCode;
    }

    private void validate(File file, JSONObject info) throws Exception {
        if (!ReleaseFiles.hash(file).equals(info.getString("sha256"))) throw new SecurityException();
        int flags = Build.VERSION.SDK_INT >= 28 ? PackageManager.GET_SIGNING_CERTIFICATES : PackageManager.GET_SIGNATURES;
        PackageInfo candidate = pm.getPackageArchiveInfo(file.getPath(), flags);
        PackageInfo self = pm.getPackageInfo(pkg, flags);
        if (candidate == null || !pkg.equals(candidate.packageName) ||
            code(candidate) != info.getLong("code") || code(candidate) <= code(self) ||
            !info.getString("version").equals(candidate.versionName) ||
            candidate.applicationInfo.minSdkVersion > Build.VERSION.SDK_INT) throw new SecurityException();
        Signature[] installed = signatures(self);
        if (installed == null || installed.length == 0 || !Arrays.equals(installed, signatures(candidate)))
            throw new SecurityException();
    }

    private static Signature[] signatures(PackageInfo p) {
        return Build.VERSION.SDK_INT >= 28 ? p.signingInfo.getApkContentsSigners() : p.signatures;
    }

    private void clear() {
        apk.delete();
        prefs.edit().remove("ready").apply();
    }

    private void ready(JSONObject info) {
        show(ui("Versão ", "Version ") + info.optString("version") + ui(" verificada e pronta para instalar.\nSeu recorde será mantido.", " verified and ready to install.\nYour high score will be kept."),
            ui("Instalar", "Install"), () -> {
                show(ui("Conferindo o arquivo…", "Checking file…"), "", null, -1);
                JOBS.execute(() -> {
                    try {
                        validate(apk, info);
                        activity.runOnUiThread(() -> install(info));
                    } catch (Exception e) {
                        clear();
                        show(ui("O arquivo mudou. Baixe novamente.", "The file changed. Download it again."), ui("Consultar", "Check"), this::check);
                    }
                });
            });
    }

    private void install(JSONObject info) {
        if (closed || activity.isDestroyed() || activity.isFinishing()) return;
        if (Build.VERSION.SDK_INT >= 26 && !pm.canRequestPackageInstalls()) {
            show(ui("O Android exige autorização para instalar a partir de Neon Rift. Depois de autorizar, volte ao jogo e toque em Instalar.", "Android requires permission to install from Neon Rift. Once granted, return to the game and tap Install."),
                ui("Abrir ajustes", "Open settings"), () -> {
                    try {
                        activity.startActivity(new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                            Uri.parse("package:" + pkg)));
                        ready(info);
                    } catch (Exception e) {
                        show(ui("A autorização não está disponível neste aparelho.", "This permission is unavailable on this device."), "", null);
                    }
                });
            return;
        }
        try {
            // The Godot Android export template supplies AndroidX FileProvider.
            Uri uri = (Uri) Class.forName("androidx.core.content.FileProvider")
                .getMethod("getUriForFile", Context.class, String.class, File.class)
                .invoke(null, activity, pkg + ".fileprovider", apk);
            Intent install = new Intent(Intent.ACTION_VIEW)
                .setDataAndType(uri, "application/vnd.android.package-archive")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            activity.startActivity(install);
            ready(info);
        } catch (Exception e) {
            show(ui("Não foi possível abrir o instalador Android.", "Unable to open the Android installer."), ui("Tentar de novo", "Retry"), () -> ready(info));
        }
    }
}
