package com.whsto.ads;

import android.app.Activity;
import androidx.annotation.NonNull;
import com.google.android.gms.ads.*;
import com.google.android.gms.ads.interstitial.*;
import com.google.android.gms.ads.rewarded.*;
import com.google.android.ump.*;
import java.util.*;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.*;

/** Google ads for the game: consent first, then one rewarded and one full-screen ad kept ready. */
public class WhstoAds extends GodotPlugin {
    private RewardedAd rewarded;
    private InterstitialAd full;
    private String rewardedId = "", fullId = "";
    private boolean minor, started, loadingR, loadingF, showing;

    public WhstoAds(Godot godot) { super(godot); }

    @NonNull @Override public String getPluginName() { return "WhstoAds"; }

    @NonNull @Override public Set<SignalInfo> getPluginSignals() {
        return new HashSet<>(Arrays.asList(new SignalInfo("rewarded_ready", Boolean.class), new SignalInfo("rewarded_closed", Boolean.class), new SignalInfo("full_closed")));
    }

    private void ui(Runnable r) { Activity a = getActivity(); if (a != null) a.runOnUiThread(r); }

    /** test: Google sample ads, which need no consent form. */
    @UsedByGodot public void start(String rewardedUnit, String fullUnit, boolean underAge, boolean test) {
        ui(() -> {
            rewardedId = rewardedUnit; fullId = fullUnit; minor = underAge;
            if (test) { init(); return; }
            Activity a = getActivity();
            ConsentInformation info = UserMessagingPlatform.getConsentInformation(a);
            ConsentRequestParameters p = new ConsentRequestParameters.Builder().setTagForUnderAgeOfConsent(minor).build();
            Runnable go = () -> { if (info.canRequestAds()) init(); };
            info.requestConsentInfoUpdate(a, p, () -> UserMessagingPlatform.loadAndShowConsentFormIfRequired(a, e -> go.run()), e -> go.run());
        });
    }

    private void init() {
        if (started) return;
        started = true;
        MobileAds.setRequestConfiguration(new RequestConfiguration.Builder()
            .setTagForUnderAgeOfConsent(minor ? RequestConfiguration.TAG_FOR_UNDER_AGE_OF_CONSENT_TRUE : RequestConfiguration.TAG_FOR_UNDER_AGE_OF_CONSENT_UNSPECIFIED)
            .setMaxAdContentRating(minor ? RequestConfiguration.MAX_AD_CONTENT_RATING_G : RequestConfiguration.MAX_AD_CONTENT_RATING_PG).build());
        Activity a = getActivity();
        new Thread(() -> MobileAds.initialize(a, s -> ui(() -> { loadRewarded(); loadFull(); }))).start();
    }

    @UsedByGodot public void refresh() { ui(() -> { if (started) { loadRewarded(); loadFull(); } }); }

    private void loadRewarded() {
        if (rewarded != null || loadingR || rewardedId.isEmpty()) return;
        loadingR = true;
        RewardedAd.load(getActivity(), rewardedId, new AdRequest.Builder().build(), new RewardedAdLoadCallback() {
            @Override public void onAdLoaded(@NonNull RewardedAd ad) { loadingR = false; rewarded = ad; emitSignal("rewarded_ready", true); }
            @Override public void onAdFailedToLoad(@NonNull LoadAdError e) { loadingR = false; emitSignal("rewarded_ready", false); }
        });
    }

    private void loadFull() {
        if (full != null || loadingF || fullId.isEmpty()) return;
        loadingF = true;
        InterstitialAd.load(getActivity(), fullId, new AdRequest.Builder().build(), new InterstitialAdLoadCallback() {
            @Override public void onAdLoaded(@NonNull InterstitialAd ad) { loadingF = false; full = ad; }
            @Override public void onAdFailedToLoad(@NonNull LoadAdError e) { loadingF = false; }
        });
    }

    @UsedByGodot public boolean fullReady() { return full != null; }

    /** The reward is reported once, after the ad closes. */
    @UsedByGodot public void showRewarded() {
        ui(() -> {
            if (showing) return;
            RewardedAd ad = rewarded; rewarded = null;
            if (ad == null) { emitSignal("rewarded_closed", false); loadRewarded(); return; }
            showing = true;
            final boolean[] earned = {false};
            ad.setFullScreenContentCallback(new FullScreenContentCallback() {
                @Override public void onAdDismissedFullScreenContent() { showing = false; emitSignal("rewarded_closed", earned[0]); loadRewarded(); }
                @Override public void onAdFailedToShowFullScreenContent(@NonNull AdError e) { showing = false; emitSignal("rewarded_closed", false); loadRewarded(); }
            });
            ad.show(getActivity(), item -> earned[0] = true);
        });
    }

    @UsedByGodot public void showFull() {
        ui(() -> {
            InterstitialAd ad = full; full = null;
            if (ad == null || showing) { emitSignal("full_closed"); loadFull(); return; }
            showing = true;
            ad.setFullScreenContentCallback(new FullScreenContentCallback() {
                @Override public void onAdDismissedFullScreenContent() { showing = false; emitSignal("full_closed"); loadFull(); }
                @Override public void onAdFailedToShowFullScreenContent(@NonNull AdError e) { showing = false; emitSignal("full_closed"); loadFull(); }
            });
            ad.show(getActivity());
        });
    }

    /** Lets the player change the consent choice later, where the law asks for it. */
    @UsedByGodot public boolean privacyNeeded() {
        Activity a = getActivity();
        return a != null && UserMessagingPlatform.getConsentInformation(a).getPrivacyOptionsRequirementStatus() == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED;
    }

    @UsedByGodot public void showPrivacy() { ui(() -> UserMessagingPlatform.showPrivacyOptionsForm(getActivity(), e -> { })); }
}
