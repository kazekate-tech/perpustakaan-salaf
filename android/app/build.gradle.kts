plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Kunci rilis (Tahap 6): dibaca dari variabel lingkungan yang diisi GitHub
// Actions dari Secrets (KUNCI_RILIS_BASE64 & KUNCI_RILIS_SANDI). Bila tidak ada
// (mis. build di PC tanpa kunci, atau Secrets belum diisi), APK ditandatangani
// dengan kunci debug seperti sebelumnya.
val kunciRilisFile = System.getenv("KUNCI_RILIS_FILE")
val kunciRilisSandi = System.getenv("KUNCI_RILIS_SANDI")
val adaKunciRilis = !kunciRilisFile.isNullOrBlank() && !kunciRilisSandi.isNullOrBlank()

android {
    namespace = "org.perpustakaansalaf.perpustakaan_salaf"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "org.perpustakaansalaf.perpustakaan_salaf"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (adaKunciRilis) {
            create("rilis") {
                storeFile = file(kunciRilisFile!!)
                storePassword = kunciRilisSandi
                keyAlias = "kitabsalaf"
                keyPassword = kunciRilisSandi
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (adaKunciRilis) {
                signingConfigs.getByName("rilis")
            } else {
                signingConfigs.getByName("debug")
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
