// a LayeredFS mod that shows a menu inside of a game. it runs in the game's process, so it can use the game's memory
// and functions directly

#include "imgui.h"
#include "nx2-imgui/overlay.h"
#include "nx2-imgui/theme.h"

static void DrawMenu()
{
    static int presses;
    PushTheme();
    ImGui::SetNextWindowPos(ImVec2(40, 40), ImGuiCond_Once);
    BeginWindow("My Mod");
    ImGui::Text("Hello from a mod");
    ImGui::Spacing();
    if (ImGui::Button("Press me"))
        presses++;
    ImGui::SameLine();
    ImGui::Text("Pressed: %d", presses);
    ImGui::End();
    PopTheme();
}

// runs before the game starts
int main() { return Overlay_Run({ .Name = "my-mod", .OnDrawMenu = DrawMenu }); }
