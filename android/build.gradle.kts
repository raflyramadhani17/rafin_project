allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir = rootProject.layout.buildDirectory
    .dir("../../build")
    .get()

rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// Paksa semua plugin (library) dikompilasi dengan compileSdk 36.
// Perlu karena plugin lama (mis. file_picker) masih memakai android-34.
subprojects {
    if (name != "app") {
        val naikkanCompileSdk: Project.() -> Unit = {
            val ext = extensions.findByName("android")
            if (ext != null) {
                val setter = ext.javaClass.methods.firstOrNull {
                    it.name == "setCompileSdk" && it.parameterCount == 1
                }
                if (setter != null) {
                    setter.invoke(ext, 36)
                } else {
                    ext.javaClass.methods
                        .firstOrNull { it.name == "compileSdkVersion" && it.parameterTypes.singleOrNull() == Int::class.javaPrimitiveType }
                        ?.invoke(ext, 36)
                }
            }
        }
        if (state.executed) naikkanCompileSdk() else afterEvaluate { naikkanCompileSdk() }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}