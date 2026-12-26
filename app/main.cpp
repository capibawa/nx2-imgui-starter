// an app for hbmenu, drawn on the GPU with drako3d. app.h has the setup and the frame loop

#include "app.h"
#include "nx2-imgui/theme.h"

static void DrawWindow()
{
    static char name[32] = "Switch 2";
    PushTheme();
    ImGui::SetNextWindowPos(ImGui::GetMainViewport()->GetCenter(), 0, ImVec2(0.5f, 0.5f));
    BeginWindow("My App");
    ImGui::Text("Hello, %s", name);
    ImGui::Spacing();
    ImGui::SetNextItemWidth(260);
    ImGui::InputText("Name", name, sizeof(name));
    ImGui::Spacing();
    ButtonIcon(0xE0EF, "+");
    ImGui::SameLine(0, 6);
    ImGui::TextDisabled("Close");
    ImGui::End();
    PopTheme();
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
