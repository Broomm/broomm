#include "flutter_window.h"

#include <optional>
#include <flutter/standard_method_codec.h>

#include "flutter/generated_plugin_registrant.h"
#include "credential_store.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  credentials_channel_ = RegisterCredentialStore(flutter_controller_->engine()->messenger());
  remote_screen_ = broomm_remote::RegisterRemoteScreen(flutter_controller_->engine()->messenger());
  host_channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(), "app.broomm/prototype",
      &flutter::StandardMethodCodec::GetInstance());
  host_channel_->SetMethodCallHandler([this](const auto& call, auto result) {
    if (call.method_name() == "show" || call.method_name() == "hide") {
      const auto* args = std::get_if<broomm_remote::Map>(call.arguments());
      const auto* value = args ? broomm_remote::field(*args, "overlay") : nullptr;
      const auto* overlay = value ? std::get_if<bool>(value) : nullptr;
      const bool paused = remote_screen_ && remote_screen_->paused_pid != 0;
      if (!broomm_remote::present_launcher(GetHandle(), call.method_name() == "show",
                                           paused && overlay && *overlay)) {
        result->Error("window", "Windows could not change Broomm's visibility.");
        return;
      }
      result->Success();
      return;
    }
    if (call.method_name() == "foregroundPid") {
      DWORD pid = 0;
      HWND foreground = GetForegroundWindow();
      if (foreground && GetWindowThreadProcessId(foreground, &pid) && pid)
        result->Success(flutter::EncodableValue(static_cast<int64_t>(pid)));
      else
        result->Success();
      return;
    }
    if (call.method_name() != "isFullscreen") {
      result->NotImplemented();
      return;
    }
    HWND window = GetHandle();
    MONITORINFO monitor{};
    monitor.cbSize = sizeof(monitor);
    RECT bounds{};
    // A maximized decorated window still has a title bar and taskbar.
    const bool fullscreen =
        !(GetWindowLongPtr(window, GWL_STYLE) & WS_CAPTION) &&
        GetMonitorInfo(MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST), &monitor) &&
        GetWindowRect(window, &bounds) && EqualRect(&bounds, &monitor.rcMonitor);
    result->Success(flutter::EncodableValue(fullscreen));
  });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  host_channel_ = nullptr;
  remote_screen_ = nullptr;
  credentials_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
