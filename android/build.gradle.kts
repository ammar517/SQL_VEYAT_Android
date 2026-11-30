plugins {
    id "com.android.application" version "8.2.1" apply false
    id "kotlin-android" version "1.9.23" apply false
    id "dev.flutter.flutter-gradle-plugin" version "1.0.0" apply false
}

group = "com.sqlveyat.app"
rootProject.name = "sql_veyat"

subprojects {
    repositories {
        google()
        mavenCentral()
    }
}

subprojects {
    group = "com.sqlveyat.app"
    version = "1.0"
}
