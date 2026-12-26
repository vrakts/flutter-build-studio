#include "notifier.h"

#include <flutter/standard_method_codec.h>
#include <shellapi.h>

#include "resource.h"

namespace {

constexpr UINT kTrayMessage = WM_APP + 71;
constexpr UINT_PTR kHideTimer = 7101;
constexpr UINT kIconId = 1;

void CopyText(const std::string& text, wchar_t* target, int size) {
  // Leaves room for the terminator; a text that is too long is cut.
  std::wstring wide(text.size() + 1, L'\0');
  int length = ::MultiByteToWideChar(CP_UTF8, 0, text.c_str(), -1, &wide[0],
                                     static_cast<int>(wide.size()));
  wide.resize(length > 0 ? length - 1 : 0);
  ::wcsncpy_s(target, size, wide.c_str(), _TRUNCATE);
}

std::string TextArgument(const flutter::EncodableMap& map, const char* key) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it == map.end()) return "";
  const auto* text = std::get_if<std::string>(&it->second);
  return text ? *text : "";
}

}  // namespace

Notifier::Notifier(flutter::FlutterEngine* engine, HWND window)
    : window_(window) {
  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      engine->messenger(), "build_studio/notifier",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler([this](const auto& call, auto result) {
    const auto* map = std::get_if<flutter::EncodableMap>(call.arguments());
    if (call.method_name() != "show" || !map) {
      result->NotImplemented();
      return;
    }
    Show(TextArgument(*map, "title"), TextArgument(*map, "body"));
    result->Success();
  });
}

Notifier::~Notifier() { Hide(); }

void Notifier::Show(const std::string& title, const std::string& body) {
  Hide();
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(data);
  data.hWnd = window_;
  data.uID = kIconId;
  data.uFlags = NIF_ICON | NIF_TIP | NIF_INFO | NIF_MESSAGE;
  data.uCallbackMessage = kTrayMessage;
  data.hIcon = ::LoadIconW(::GetModuleHandleW(nullptr),
                           MAKEINTRESOURCEW(IDI_APP_ICON));
  data.dwInfoFlags = NIIF_USER | NIIF_NOSOUND;
  CopyText("Flutter Build Studio", data.szTip, ARRAYSIZE(data.szTip));
  CopyText(title, data.szInfoTitle, ARRAYSIZE(data.szInfoTitle));
  CopyText(body, data.szInfo, ARRAYSIZE(data.szInfo));
  visible_ = ::Shell_NotifyIconW(NIM_ADD, &data) == TRUE;
  ::SetTimer(window_, kHideTimer, 15000, nullptr);
  if (::GetForegroundWindow() != window_) {
    FLASHWINFO flash{sizeof(flash), window_, FLASHW_TRAY | FLASHW_TIMERNOFG, 3, 0};
    ::FlashWindowEx(&flash);
  }
}

void Notifier::Hide() {
  ::KillTimer(window_, kHideTimer);
  if (!visible_) return;
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(data);
  data.hWnd = window_;
  data.uID = kIconId;
  ::Shell_NotifyIconW(NIM_DELETE, &data);
  visible_ = false;
}

bool Notifier::HandleMessage(UINT message, WPARAM wparam, LPARAM lparam) {
  if (message == WM_TIMER && wparam == kHideTimer) {
    Hide();
    return true;
  }
  if (message != kTrayMessage) return false;
  if (LOWORD(lparam) == NIN_BALLOONUSERCLICK ||
      LOWORD(lparam) == WM_LBUTTONUP) {
    if (::IsIconic(window_)) ::ShowWindow(window_, SW_RESTORE);
    ::SetForegroundWindow(window_);
    Hide();
  }
  return true;
}
