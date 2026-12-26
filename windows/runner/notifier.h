#ifndef RUNNER_NOTIFIER_H_
#define RUNNER_NOTIFIER_H_

#include <flutter/encodable_value.h>
#include <flutter/flutter_engine.h>
#include <flutter/method_channel.h>
#include <windows.h>

#include <memory>
#include <string>

// Shows a Windows notification when Dart asks for it. The tray icon it needs
// goes away again by itself.
class Notifier {
 public:
  Notifier(flutter::FlutterEngine* engine, HWND window);
  ~Notifier();

  // Returns true if the message was the notifier's own.
  bool HandleMessage(UINT message, WPARAM wparam, LPARAM lparam);

 private:
  void Show(const std::string& title, const std::string& body);
  void Hide();

  HWND window_;
  bool visible_ = false;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
};

#endif  // RUNNER_NOTIFIER_H_
