import java.util.Properties

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Files that must never be committed live in config/ at the repository root
// (git-ignored). See config/README.md.
val localConfigDir: File = rootProject.projectDir.parentFile.resolve("config")
val signingDir: File = localConfigDir.resolve("signing")

// Release signing, first match wins: config/signing/key.properties, the older
// android/key.properties, or the USAYD_KEYSTORE_* environment variables in CI.
// A relative storeFile is resolved against config/signing/ for the first, and
// against android/app/ (as before) for the others. Without any of them,
// release builds stay unsigned — debug keys are never used for release.
val keystorePropertiesFile: File? =
    listOf(signingDir.resolve("key.properties"), rootProject.file("key.properties"))
        .firstOrNull { it.isFile }
val keystoreProperties = Properties().apply {
    keystorePropertiesFile?.inputStream()?.use { load(it) }
}

fun signingValue(key: String, env: String): String? =
    keystoreProperties.getProperty(key) ?: System.getenv(env)

val releaseStoreFile: File? = signingValue("storeFile", "USAYD_KEYSTORE_PATH")?.let { path ->
    val fromConfigDir =
        keystorePropertiesFile?.parentFile == signingDir && keystoreProperties.getProperty("storeFile") != null
    (if (fromConfigDir) signingDir else projectDir).resolve(path)
}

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
                storeFile = releaseStoreFile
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

// Firebase client config: config/<flavor>/google-services.json (git-ignored;
// `make firebase-config`). The plugin reads only that file, not
// android/app/src/<flavor>/. Without it (CI) the build still succeeds and the
// app runs with Firebase off. See docs/FIREBASE_CRASHLYTICS.md.
googleServices {
    missingGoogleServicesStrategy =
        com.google.gms.googleservices.GoogleServicesPlugin.MissingGoogleServicesStrategy.WARN
}

// Runs after the Google Services plugin has registered its task for the
// variant, so this list replaces the plugin's default search path.
androidComponents {
    onVariants { variant ->
        val flavor = variant.flavorName
        if (!flavor.isNullOrEmpty()) {
            val variantName = variant.name.replaceFirstChar(Char::uppercaseChar)
            val googleServicesJson = localConfigDir.resolve("$flavor/google-services.json")
            tasks.named<com.google.gms.googleservices.GoogleServicesTask>("process${variantName}GoogleServices") {
                googleServicesJsonFiles.set(listOf(googleServicesJson))
            }
            // Without the Firebase config there is no Firebase app to send the
            // R8 mapping file to, and its upload task would fail the release
            // build (as in CI). With the config, release builds upload it.
            if (!googleServicesJson.isFile) {
                tasks.matching { it.name == "uploadCrashlyticsMappingFile$variantName" }
                    .configureEach { enabled = false }
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
