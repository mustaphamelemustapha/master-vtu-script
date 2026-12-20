import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("org.jetbrains.kotlin.plugin.compose")
    id("com.google.gms.google-services")
}

val defaultKeystoreProperties = Properties()
val defaultKeystorePropertiesFile = rootProject.file("key.properties")
if (defaultKeystorePropertiesFile.exists()) {
    FileInputStream(defaultKeystorePropertiesFile).use { defaultKeystoreProperties.load(it) }
}
val hasDefaultReleaseSigning =
    listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
        .all { !defaultKeystoreProperties.getProperty(it).isNullOrBlank() }

val mzdataKeystoreProperties = Properties()
val mzdataKeystorePropertiesFile = listOf(
    rootProject.file("mzdata-key.properties"),
    file("/Users/mustaphamelemustapha/Code/VTU/keys/mzdata-key.properties")
).firstOrNull { it.exists() }
if (mzdataKeystorePropertiesFile != null) {
    FileInputStream(mzdataKeystorePropertiesFile).use { mzdataKeystoreProperties.load(it) }
}
val hasMzdataReleaseSigning =
    listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
        .all { !mzdataKeystoreProperties.getProperty(it).isNullOrBlank() }

val mzStoreFilePath = mzdataKeystoreProperties.getProperty("storeFile") ?: "upload-keystore.jks"
val mzStoreFile = listOf(
    file(mzStoreFilePath),
    rootProject.file(mzStoreFilePath),
    file("/Users/mustaphamelemustapha/Code/VTU/keys/mzdata-upload-keystore.jks"),
    file("/Users/mustaphamelemustapha/Code/VTU/keys/$mzStoreFilePath")
).firstOrNull { it.exists() }

android {
    namespace = "com.mmtech.kullomadata"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.mmtech.axisvtu"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (hasDefaultReleaseSigning) {
                storeFile = file(defaultKeystoreProperties.getProperty("storeFile"))
                storePassword = defaultKeystoreProperties.getProperty("storePassword")
                keyAlias = defaultKeystoreProperties.getProperty("keyAlias")
                keyPassword = defaultKeystoreProperties.getProperty("keyPassword")
            }
        }
        create("mzdataRelease") {
            if (hasMzdataReleaseSigning && mzStoreFile != null) {
                storeFile = mzStoreFile
                storePassword = mzdataKeystoreProperties.getProperty("storePassword")
                keyAlias = mzdataKeystoreProperties.getProperty("keyAlias")
                keyPassword = mzdataKeystoreProperties.getProperty("keyPassword")
            }
        }
    }

    flavorDimensions += "brand"
    productFlavors {
        create("meledata") {
            dimension = "brand"
            applicationId = "com.mmtech.axisvtu"
            resValue("string", "app_name", "MELE DATA")
            versionCode = 45
            versionName = "1.2.8"
            if (hasDefaultReleaseSigning) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
        create("mzdata") {
            dimension = "brand"
            applicationId = "com.mzdata.app"
            resValue("string", "app_name", "MZ DATA")
            versionCode = 15
            versionName = "1.0.13"
            if (hasMzdataReleaseSigning && mzStoreFile != null) {
                signingConfig = signingConfigs.getByName("mzdataRelease")
            }
        }
        create("kullomadata") {
            dimension = "brand"
            applicationId = "com.kullomadata.app"
            resValue("string", "app_name", "KULLOMA DATA")
            versionCode = 52
            versionName = "1.0.4"
            if (hasDefaultReleaseSigning) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
        create("yaskudata") {
            dimension = "brand"
            applicationId = "com.yaskudata.app"
            resValue("string", "app_name", "YASKU DATA")
            versionCode = 1
            versionName = "1.0.0"
            if (hasDefaultReleaseSigning) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }

    buildTypes {
        release {
            // signingConfig is set per productFlavor above
        }
    }

    buildFeatures {
        compose = true
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.appcompat:appcompat:1.6.1")
    implementation("com.google.android.material:material:1.9.0")
    implementation(platform("androidx.compose:compose-bom:2025.02.00"))
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.material:material-icons-extended")
    implementation("androidx.compose.foundation:foundation")
}
