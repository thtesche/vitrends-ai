import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")

    // Built-in Kotlin (AGP 9): no separate Kotlin Gradle plugin needed.
    // The Flutter Gradle Plugin must be applied after the Android plugin.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "de.health.vitrends_ai"
    // health 14 requires compileSdk 37 (Flutter 3.50 default is 36).
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.toVersion("17")
        targetCompatibility = JavaVersion.toVersion("17")
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "de.health.vitrends_ai"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    lint {
        // Lint-Vital crasht aktuell in image_picker_android (Lint-Bug).
        checkReleaseBuilds = false
    }

    // Release-Signing aus android/key.properties (nicht im Repo, gitignored).
    // Fehlt die Datei, wird automatisch mit debug signiert (nur lokal).
    val keystorePropertiesFile = rootProject.file("key.properties")
    val keystoreProperties = Properties().apply {
        if (keystorePropertiesFile.exists()) {
            FileInputStream(keystorePropertiesFile).use { load(it) }
        }
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // R8 bleibt bewusst aus: Flutter-Plugins (u.a. health) nutzen
            // Reflection; Gain ist bei Play-Verteilung minimal. Bei Bedarf
            // mit ausgiebigem Test aktivierbar (isMinifyEnabled = true).
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}

configurations.all {
    resolutionStrategy {
        force("androidx.core:core:1.18.0")
        force("androidx.core:core-ktx:1.18.0")
        force("androidx.health.connect:connect-client:1.2.0-alpha02")
    }
}
