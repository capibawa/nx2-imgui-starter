// a LayeredFS mod that shows a menu inside of a game. it runs in the game's process, so it can use the game's memory
// and functions directly

#include "imgui.h"
#include "nx2-imgui/overlay.h"
#include "nx2-imgui/theme.h"

static void DrawMenu()
{
    static int presses;
    ImGui::SetNextWindowPos(ImVec2(40, 40), ImGuiCond_Once);
    if (Theme::BeginWindow("My Mod"))
    {
        Theme::AlignFirstText();
        ImGui::Text("Hello from a mod");
        if (Theme::Button("Press me"))
            presses++;
        ImGui::SameLine();
        ImGui::Text("Pressed: %d", presses);
    }
    Theme::EndWindow();
}

// runs before the game starts
int main() { return Overlay_Run({ .Name = "my-mod", .OnDrawMenu = DrawMenu }); }
