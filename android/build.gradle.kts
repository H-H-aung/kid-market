allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
rootProject.layout.buildDirectory
        .dir("../../build_kidsmart")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// Flutter normally installs the APK from the project's standard build path.
// Keep that file in sync while Gradle uses the separate, healthy build folder.
val flutterApkMirror = tasks.register("mirrorDebugApkForFlutter") {
    doLast {
        val source = newBuildDir.file("app/outputs/flutter-apk/app-debug.apk").asFile
        val destination = rootProject.projectDir.parentFile.resolve(
            "build/app/outputs/flutter-apk/app-debug.apk"
        )
        destination.parentFile.mkdirs()
        source.copyTo(destination, overwrite = true)
    }
}

project(":app") {
    tasks.named("assembleDebug") {
        finalizedBy(flutterApkMirror)
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
