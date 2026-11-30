import com.android.build.api.variant.LibraryAndroidComponentsExtension

apply(from = "legacy-repositories.gradle")

allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    plugins.withId("com.android.library") {
        if (name == "camera_android_camerax") {
            // CameraX 1.6.0 exposes this type to javac. Remove after upgrading to 1.6.2.
            dependencies.add("compileOnly", "androidx.concurrent:concurrent-futures:1.2.0")
        }
        extensions.configure<LibraryAndroidComponentsExtension> {
            // Some plugins target newer APIs than the Flutter SDK default.
            finalizeDsl { it.compileSdk = maxOf(it.compileSdk ?: 37, 37) }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
