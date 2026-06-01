plugins {
    id("com.android.application")
    // Firebase সাপোর্ট
    id("com.google.gms.google-services")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.online_movie"
    // প্লাগইনগুলোর রিকোয়ারমেন্ট অনুযায়ী ৩৬ করা হলো
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.example.online_movie"

        // SSLCommerz এবং Razorpay-এর জন্য অবশ্যই ২১ হতে হবে
        minSdk = flutter.minSdkVersion
        // এটিও ৩৬ করে দিন যাতে কোনো ওয়ার্নিং না থাকে
        targetSdk = 36

        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // মেথড সংখ্যা বেড়ে গেলে এটি অবশ্যই প্রয়োজন
        multiDexEnabled = true
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("debug")

            // KTS ফাইলে এই নামগুলো এভাবে লিখতে হয়
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // MultiDex সাপোর্ট
    implementation("androidx.multidex:multidex:2.0.1")
}
