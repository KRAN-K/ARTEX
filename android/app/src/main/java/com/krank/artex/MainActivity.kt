package com.krank.artex

import android.app.Activity
import android.app.AlertDialog
import android.os.Bundle
import android.view.View
import android.webkit.WebChromeClient
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.Button
import android.widget.TextView
import android.widget.Toast

class MainActivity : Activity() {
    private lateinit var web: WebView
    private val prefs by lazy { getSharedPreferences("artex", MODE_PRIVATE) }
    private val defaultUrl = "http://127.0.0.1:8787"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        web = WebView(this).apply {
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.allowFileAccess = false
            settings.allowContentAccess = false
            settings.mixedContentMode = android.webkit.WebSettings.MIXED_CONTENT_NEVER_ALLOW
            webViewClient = WebViewClient()
            webChromeClient = WebChromeClient()
        }
        setContentView(web)
        val url = prefs.getString("url", null)
        if (url.isNullOrBlank()) showConnectDialog() else load(url)
    }

    private fun load(value: String) {
        val url = value.trim().trimEnd('/')
        if (!(url.startsWith("https://") || url.startsWith("http://"))) {
            Toast.makeText(this, "Enter a valid http:// or https:// address", Toast.LENGTH_LONG).show()
            showConnectDialog()
            return
        }
        prefs.edit().putString("url", url).apply()
        web.loadUrl(url)
    }

    private fun showConnectDialog() {
        val field = EditText(this).apply {
            hint = "http://192.168.1.50:8787"
            setSingleLine(true)
            setText(prefs.getString("url", defaultUrl))
        }
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(48, 20, 48, 0)
            addView(TextView(this@MainActivity).apply {
                text = "Enter the address of your ARTEX server. Use HTTPS for remote connections; HTTP is intended only for trusted local networks."
            })
            addView(field)
        }
        AlertDialog.Builder(this)
            .setTitle("Connect to ARTEX")
            .setView(layout)
            .setPositiveButton("Connect") { _, _ -> load(field.text.toString()) }
            .setNeutralButton("Use this device") { _, _ -> load(defaultUrl) }
            .setNegativeButton("Cancel", null)
            .show()
    }

    override fun onBackPressed() {
        if (::web.isInitialized && web.canGoBack()) web.goBack() else showConnectDialog()
    }

    override fun onDestroy() {
        if (::web.isInitialized) web.destroy()
        super.onDestroy()
    }
}
