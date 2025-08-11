plugins {
    id("com.android.application")
    id("kotlin-android") // ต้องมีบรรทัดนี้
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.ram_chatbot_app"
    compileSdk = flutter.compileSdkVersion

    // หมายเหตุ: ndkVersion ควรใช้เวอร์ชันที่เสถียร
    // สามารถใช้ค่าเริ่มต้น หรือกำหนดเองเป็นเวอร์ชันที่ต้องการได้
    // ndkVersion = "25.1.8937393"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.example.ram_chatbot_app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // คำเตือน: ห้ามใช้ 'debug' signing สำหรับแอปที่จะเผยแพร่
            // ต้องสร้าง signingConfig สำหรับ release โดยเฉพาะ
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // นี่คือการเปิดใช้งาน core library desugaring
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}