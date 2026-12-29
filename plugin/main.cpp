// a kaihen plugin with a menu, and a hud that stays on screen in games

#include "imgui.h"
#include "nx2-imgui/overlay.h"
#include "nx2-imgui/theme.h"
#include <stdio.h>

static bool g_CanSave; // the settings could be read
static bool g_HasSaveFailed;

static void LoadSettings()
{
    char text[64];
    int is_shown;
    g_CanSave = Overlay_LoadSettings(text, sizeof(text));
    if (g_CanSave && sscanf(text, "shown = %d", &is_shown) == 1)
        Overlay_SetHudShown(is_shown != 0);
}

static void DrawMenu()
{
    static constexpr float width = 400;
    ImGui::SetNextWindowPos(ImVec2(40, 100), ImGuiCond_Once);
    if (Theme::BeginWindow("My Plugin"))
    {
        Theme::AlignFirstText();
        ImGui::Text("Hello from a plugin");
        bool is_shown = Overlay_IsHudShown();
        if (Theme::Settings(width).Switch("Show the HUD", &is_shown))
        {
            Overlay_SetHudShown(is_shown);
            g_HasSaveFailed = !Overlay_SaveSettings(is_shown ? "shown = 1\n" : "shown = 0\n");
        }
        if (!g_CanSave || g_HasSaveFailed)
            Theme::TextWrapped(Theme::ErrorColor, width, g_CanSave ? "Can't save that, see the plugin's log" : "Can't read the settings, so changes aren't saved");
        // to the list of plugins, or out of the menu if it was opened without the list
        if (Theme::BackButton())
            Overlay_GoBack();
    }
    Theme::EndWindow();
}

static void DrawHud()
{
    const OverlayStatus& status = Overlay_GetStatus();
    Theme::BeginHud("My HUD", 0, 0);
    ImGui::Text("%s, %dx%d", status.Handheld ? "Handheld" : "Docked", status.Width, status.Height);
    Theme::EndHud();
}

int main()
{
    OverlayInfo info = {};
    info.Name = "my-plugin";
    info.Title = "My Plugin";
    info.Version = "1.0.0";
    info.Author = "Me";
    info.Repository = "github.com/me/my-plugin";
    info.OnDrawMenu = DrawMenu;
    info.OnDrawHud = DrawHud;
    info.OnStart = LoadSettings;
    return Overlay_Run(info);
}
