package com.orbitcommunity.orbit

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    /**
     * Back on the first screen sends Orbit to the background instead of ending
     * it, so returning is instant and the opening only plays on a real start.
     */
    override fun popSystemNavigator(): Boolean = moveTaskToBack(true)
}
