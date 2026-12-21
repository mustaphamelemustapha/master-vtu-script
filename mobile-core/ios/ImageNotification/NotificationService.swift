import UserNotifications

class NotificationService: UNNotificationServiceExtension {
    var contentHandler: ((UNNotificationContent) -> Void)?
    var bestAttemptContent: UNMutableNotificationContent?

    override func didReceive(
        _ request: UNNotificationRequest,
        withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void
    ) {
        self.contentHandler = contentHandler
        self.bestAttemptContent = (request.content.mutableCopy() as? UNMutableNotificationContent)

        guard let bestAttemptContent = bestAttemptContent else {
            contentHandler(request.content)
            return
        }

        let userInfo = request.content.userInfo
        let fcmOptions = userInfo["fcm_options"] as? [AnyHashable: Any]
        let imageUrlString = (fcmOptions?["image"] as? String)
            ?? (userInfo["image_url"] as? String)
            ?? (userInfo["image"] as? String)

        guard let rawUrl = imageUrlString?.trimmingCharacters(in: .whitespacesAndNewlines),
              !rawUrl.isEmpty,
              let url = URL(string: rawUrl) else {
            contentHandler(bestAttemptContent)
            return
        }

        URLSession.shared.downloadTask(with: url) { tempUrl, _, _ in
            defer { contentHandler(bestAttemptContent) }
            guard let tempUrl = tempUrl else { return }

            let ext = url.pathExtension.isEmpty ? "jpg" : url.pathExtension
            let destUrl = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
                .appendingPathExtension(ext)

            do {
                try FileManager.default.moveItem(at: tempUrl, to: destUrl)
                let attachment = try UNNotificationAttachment(
                    identifier: "fcm_image",
                    url: destUrl,
                    options: nil
                )
                bestAttemptContent.attachments = [attachment]
            } catch {
                // Deliver notification without image if attachment fails
            }
        }.resume()
    }

    override func serviceExtensionTimeWillExpire() {
        if let contentHandler = contentHandler, let bestAttemptContent = bestAttemptContent {
            contentHandler(bestAttemptContent)
        }
    }
}
