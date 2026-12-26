// a kaihen plugin with a menu, and a hud that stays on screen in games

#include "imgui.h"
#include "nx2-imgui/overlay.h"
#include "nx2-imgui/theme.h"

static void DrawMenu()
{
    PushTheme();
    ImGui::SetNextWindowPos(ImVec2(40, 100), ImGuiCond_Once);
    BeginWindow("My Plugin");
    ImGui::Text("Hello from a plugin");
    bool is_shown = Overlay_IsHudShown();
    if (ThemeCheckbox("Show the HUD", &is_shown))
        Overlay_SetHudShown(is_shown);
    ImGui::End();
    PopTheme();
}

static void DrawHud()
{
    const OverlayStatus& status = Overlay_GetStatus();
    ImGui::SetNextWindowPos(ImVec2(16, 16));
    ImGui::SetNextWindowBgAlpha(0.6f);
    ImGui::Begin("My HUD", nullptr, ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoInputs | ImGuiWindowFlags_NoFocusOnAppearing |
                                    ImGuiWindowFlags_AlwaysAutoResize);
    ImGui::Text("%s, %dx%d", status.Handheld ? "Handheld" : "Docked", status.Width, status.Height);
    ImGui::End();
}

int main() { return Overlay_Run({ .Name = "my-plugin", .DrawMenu = DrawMenu, .DrawHud = DrawHud }); }
