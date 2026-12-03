import java.util.Properties

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: android/key.properties locally (git-ignored), or the
// USAYD_KEYSTORE_* environment variables in CI. Without either, release
// builds stay unsigned — debug keys are never used for release.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

fun signingValue(key: String, env: String): String? =
    keystoreProperties.getProperty(key) ?: System.getenv(env)

val releaseStoreFile = signingValue("storeFile", "USAYD_KEYSTORE_PATH")

android {
    namespace = "academy.usayd.usayd_flutter"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        // AGP 9 disables resValue by default; the flavors below use it for app_name.
        resValues = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "academy.usayd.learner"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "environment"

    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Usayd Dev")
        }
        create("staging") {
            dimension = "environment"
            applicationIdSuffix = ".stg"
            resValue("string", "app_name", "Usayd Staging")
        }
        create("prod") {
            dimension = "environment"
            resValue("string", "app_name", "أكاديمية أُسَيْد")
        }
    }

    signingConfigs {
        if (releaseStoreFile != null) {
            create("release") {
                storeFile = file(releaseStoreFile)
                storePassword = signingValue("storePassword", "USAYD_KEYSTORE_PASSWORD")
                keyAlias = signingValue("keyAlias", "USAYD_KEY_ALIAS")
                keyPassword = signingValue("keyPassword", "USAYD_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Upload key (Play App Signing). Never fall back to debug keys.
            signingConfig = signingConfigs.findByName("release")
        }
    }
}

// Firebase client config is git-ignored: android/app/src/<flavor>/google-services.json
// from scripts/firebase/fetch_config.sh. Without it (CI) the build still
// succeeds and the app runs with Firebase off. See docs/FIREBASE_CRASHLYTICS.md.
googleServices {
    missingGoogleServicesStrategy =
        com.google.gms.googleservices.GoogleServicesPlugin.MissingGoogleServicesStrategy.WARN
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
