package com.snapplate.spike

import android.app.Application
import com.google.firebase.Firebase
import com.google.firebase.appcheck.appCheck
import com.google.firebase.appcheck.debug.DebugAppCheckProviderFactory
import com.google.firebase.initialize

/**
 * Spike S5 (#6): initialise Firebase and App Check before any AI Logic call.
 *
 * The debug provider prints a debug secret to logcat on first run; that secret must be
 * registered in the Firebase console (App Check > Manage debug tokens) and never committed.
 */
class SnapplateSpikeApp : Application() {
    override fun onCreate() {
        super.onCreate()
        Firebase.initialize(this)
        Firebase.appCheck.installAppCheckProviderFactory(DebugAppCheckProviderFactory.getInstance())
    }
}
