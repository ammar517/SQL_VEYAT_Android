plugins {
    id "com.android.application"
    id "kotlin-android"
    id "dev.flutter.flutter-gradle-plugin"
}

android {
    namespace = "com.sqlveyat.app"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.sqlveyat.app"
        minSdk = 24
        targetSdk = 34
        versionCode = 1
        versionName = "1.600.0"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.debug
            minifyEnabled = true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}

flutter {
    source = "../.."
}
