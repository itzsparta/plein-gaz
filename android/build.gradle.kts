allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// Kotlin 2.x dropped support for languageVersion < 1.8.
// Force all subproject Kotlin compile tasks (e.g. sentry_flutter) to 1.9.
subprojects {
    plugins.withId("kotlin-android") {
        tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinJvmCompile>()
            .configureEach {
                compilerOptions {
                    languageVersion.set(
                        org.jetbrains.kotlin.gradle.dsl.KotlinVersion.KOTLIN_1_9
                    )
                    apiVersion.set(
                        org.jetbrains.kotlin.gradle.dsl.KotlinVersion.KOTLIN_1_9
                    )
                }
            }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
