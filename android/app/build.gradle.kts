import java.io.FileInputStream
import java.util.Properties

allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
        maven { url = uri("https://api.mapbox.com/downloads/v2/releases/maven")}
    }
}

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

apply(plugin = "com.google.gms.google-services")

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

val envName: String = project.findProperty("FLAVOR") as String?
    ?: System.getenv("FLAVOR")
    ?: "dev"
val env = loadEnv(envName)

android {
    namespace = "com.onexway.oneship_driver"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    val flutterBuildMode: String = if (project.hasProperty("flutterBuildMode")) {
        project.property("flutterBuildMode").toString()
    } else {
        "debug"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = env["ANDROID_BUNDLE_ID"].toString()
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = env["VERSION_CODE"].toString().toInt()
        versionName = env["VERSION_NAME"].toString()
        val appName = env["APP_NAME"].toString()

        resValue(
            "string",
            "app_name",
            appName
        )
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")

        }

    }
}
dependencies {
    // Use 'val' to declare a variable in Kotlin
    val cameraxVersion = "1.5.2"
    // Wrap each dependency in parentheses
    implementation("androidx.camera:camera-core:${cameraxVersion}")
    implementation("androidx.camera:camera-camera2:${cameraxVersion}")
    implementation("androidx.camera:camera-lifecycle:${cameraxVersion}")
    implementation("androidx.camera:camera-view:${cameraxVersion}")
    implementation("com.google.mlkit:text-recognition:16.0.1")
    implementation("com.google.guava:guava:33.5.0-android")
    implementation("com.google.mlkit:face-detection:16.1.7")
    implementation("com.google.mlkit:barcode-scanning:17.3.0")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}



flutter {
    source = "../.."
}

tasks.matching { it.name.contains("assembleRelease") }.configureEach {
    doLast {
        val apkDirs = listOf(
            file("$buildDir/outputs/flutter-apk"),
            file("$buildDir/outputs/apk/release")
        )

        val localProps = Properties()
        val localPropsFile = rootProject.file("local.properties")
        if (localPropsFile.exists()) {
            localProps.load(localPropsFile.inputStream())
        }

        val versionName = env["VERSION_NAME"].toString()

        apkDirs.forEach { dir ->
            if (!dir.exists()) return@forEach

            dir.listFiles()?.forEach { file ->
                if (file.name == "app-arm64-v8a-release.apk") {
                    val envName = env["ENV"]
                    val newFile = File(dir, "oneship-$envName-$versionName.apk")
                    file.copyTo(newFile, overwrite = true)

                    println("✅ APK renamed to: ${newFile.absolutePath}")
                    println("✅ Build .apk file successfully")
                }
            }
        }
    }
}


fun loadEnv(env: String): Properties {
    val props = Properties()
    val envFile = rootProject.file("../.env.$env")

    if (!envFile.exists()) {
        throw GradleException("❌ Env file not found: ${envFile.absolutePath}")
    }

    FileInputStream(envFile).use { props.load(it) }
    return props
}
