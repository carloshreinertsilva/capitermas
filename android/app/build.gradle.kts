import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// A chave de envio da Google Play fica fora do repositório: ou em
// android/key.properties (no seu computador) ou em variáveis de ambiente
// (no CI, vindas dos secrets do GitHub). Sem ela, o build de release usa a
// chave de debug: serve para testar, mas a Play Store recusa.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
fun signingValue(name: String, env: String): String? =
    keyProperties.getProperty(name) ?: System.getenv(env)
val uploadStoreFile = signingValue("storeFile", "CAPI_KEYSTORE_PATH")

android {
    namespace = "com.capitermas.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Nunca mude depois do primeiro envio à Google Play.
        applicationId = "com.capitermas.app"
        // Como o CapiBlocks: os valores padrão do Flutter.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Vem do pubspec.yaml (version: nome+código). O código precisa subir
        // a cada envio à loja.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (uploadStoreFile != null) {
            create("upload") {
                storeFile = rootProject.file(uploadStoreFile)
                storePassword = signingValue("storePassword", "CAPI_KEYSTORE_PASSWORD")
                keyAlias = signingValue("keyAlias", "CAPI_KEY_ALIAS")
                keyPassword = signingValue("keyPassword", "CAPI_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (uploadStoreFile != null) {
                signingConfigs.getByName("upload")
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
