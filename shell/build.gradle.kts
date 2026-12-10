plugins {
    id("rikkahub.android.library.compose")
}

android {
    namespace = "com.mohe.shell"
}

dependencies {
    implementation(project(":liquidui"))
    implementation(platform(libs.androidx.compose.bom))
    implementation(libs.androidx.ui)
    implementation(libs.androidx.foundation)
    implementation(libs.androidx.material3)
    implementation(libs.androidx.ui.tooling.preview)
    debugImplementation(libs.androidx.ui.tooling)
    testImplementation(libs.junit)
}
