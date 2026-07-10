// Top-level build file where you can add configuration options common to all sub-projects/modules.
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // AGP version ko check kar lein, AGP 8.x ke liye ye standard hai
        classpath("com.android.tools.build:gradle:8.2.1")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)

    // Fix for legacy packages like ssh2 that lack namespace
    afterEvaluate {
        val project = this
        val android = project.extensions.findByName("android")
        if (android != null) {
            val androidConfig = android as? com.android.build.gradle.BaseExtension
            if (androidConfig != null && androidConfig.namespace == null) {
                androidConfig.namespace = "com.example.${project.name.replace("-", ".")}"
            }
        }
    }

    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}