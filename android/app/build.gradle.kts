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
    namespace = "com.capifind.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Nunca mude depois do primeiro envio à Google Play.
        applicationId = "com.capifind.app"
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
            // Sem R8 (encolher/ofuscar) no lançamento. O plugin do Flutter
            // liga o R8 por padrão, e dois outros apps do mesmo dono já
            // tiveram versão de lançamento que não abria porque ele tirou
            // classes usadas por nome (Kotlin/shared_preferences num,
            // WorkManager do AdMob no outro). O APK fica um pouco maior, mas
            // abre igual à versão de teste. As regras de
            // proguard-rules.pro ficam para o dia em que o R8 voltar.
            isMinifyEnabled = false
            isShrinkResources = false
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
