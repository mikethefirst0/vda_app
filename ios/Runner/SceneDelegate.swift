import Flutter
import UIKit

/// Covers the app content while the scene is inactive, so that the app
/// switcher snapshot does not show it.
final class PrivacyCover {
  static let shared = PrivacyCover()

  var hidden = false {
    didSet {
      if !hidden { remove() }
    }
  }

  private var cover: UIView?

  private init() {
    // Delivered synchronously on the main thread, before the snapshot is taken.
    let center = NotificationCenter.default
    center.addObserver(
      forName: UIScene.willDeactivateNotification, object: nil, queue: .main
    ) { [weak self] note in
      self?.show(in: note.object as? UIWindowScene)
    }
    center.addObserver(
      forName: UIScene.didActivateNotification, object: nil, queue: .main
    ) { [weak self] _ in
      self?.remove()
    }
  }

  private func show(in scene: UIWindowScene?) {
    guard hidden, cover == nil, let windows = scene?.windows,
      let window = windows.first(where: { $0.isKeyWindow }) ?? windows.first
    else { return }

    let view = UIView(frame: window.bounds)
    view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    view.backgroundColor = .systemBackground

    let lock = UIImageView(image: UIImage(systemName: "lock.fill"))
    lock.tintColor = .secondaryLabel
    lock.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(lock)
    NSLayoutConstraint.activate([
      lock.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      lock.centerYAnchor.constraint(equalTo: view.centerYAnchor),
    ])

    window.addSubview(view)
    cover = view
  }

  private func remove() {
    cover?.removeFromSuperview()
    cover = nil
  }
}

class SceneDelegate: FlutterSceneDelegate {

}
