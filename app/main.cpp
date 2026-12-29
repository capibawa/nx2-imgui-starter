// an app for hbmenu, drawn on the GPU with drako3d. app.h does the setup, and shows each frame

#include "app.h"
#include "nx2-imgui/theme.h"

static void DrawWindow()
{
    static char name[32] = "Switch 2";
    ImGui::SetNextWindowPos(ImGui::GetMainViewport()->GetCenter(), ImGuiCond_Always, ImVec2(0.5f, 0.5f));
    if (Theme::BeginWindow("My App"))
    {
        Theme::AlignFirstText();
        ImGui::Text("Hello, %s", name);
        Theme::Settings(400).Field("Name", 220, [](const char* id) { return ImGui::InputText(id, name, sizeof(name)); });
        Theme::KeyHint({ ImGuiKey_GamepadStart }, "Close");
    }
    Theme::EndWindow();
}

int main()
{
    App app;
    app.Create();
    while (app.BeginFrame())
    {
        DrawWindow();
        app.EndFrame();
    }
    app.Destroy();
    return 0;
}
