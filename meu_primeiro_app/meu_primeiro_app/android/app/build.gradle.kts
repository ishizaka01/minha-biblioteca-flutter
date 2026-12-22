
import java.util.Properties

plugins {
    id("com.android.application")

    // Configuração do Firebase
    id("com.google.gms.google-services")

    // Plugin Flutter
    id("dev.flutter.flutter-gradle-plugin")
}

// Carregar configurações da assinatura.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use {
        keystoreProperties.load(it)
    }
}

android {
    namespace = "com.example.meu_primeiro_app"

    // 37: exigido pelo permission_handler 13 (recurso nativo da câmera).
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.example.meu_primeiro_app"

        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion

        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Configuração da chave de assinatura.
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")

            storeFile = keystoreProperties
                .getProperty("storeFile")
                ?.let { file(it) }

            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    // Configuração de compilação.
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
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
