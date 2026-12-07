import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var engineSuspended = false

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else {
            return
        }

        let documentsDirectory = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
        let modsDirectory = documentsDirectory.appendingPathComponent(
            "mods",
            isDirectory: true
        )

        do {
            try FileManager.default.createDirectory(
                at: modsDirectory,
                withIntermediateDirectories: true
            )
        } catch {
            NSLog("Could not create Documents/mods: %@", String(describing: error))
        }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = EngineGLViewController()
        window.makeKeyAndVisible()
        self.window = window
    }

    func sceneWillResignActive(_ scene: UIScene) {
        if let controller = window?.rootViewController as? EngineGLViewController,
           controller.engineStarted {
            BallisticaIOSSetAppActive(0)
        }
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        if let controller = window?.rootViewController as? EngineGLViewController,
           controller.engineStarted {
            BallisticaIOSSetAppActive(1)
        }
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        if engineSuspended {
            BallisticaIOSUnsuspendApp()
            (window?.rootViewController as? EngineGLViewController)?
                .setRenderingPaused(false)
            engineSuspended = false
        }
        UIApplication.shared.isIdleTimerDisabled = true
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        if let controller = window?.rootViewController as? EngineGLViewController,
           controller.engineStarted {
            controller.setRenderingPaused(true)
            BallisticaIOSSuspendApp()
            engineSuspended = true
        }
        UIApplication.shared.isIdleTimerDisabled = false
    }
}
