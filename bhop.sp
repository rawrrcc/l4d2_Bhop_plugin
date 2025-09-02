#include <sourcemod>
#include <sdktools>
#include <clientprefs>

#define PLUGIN_NAME "rawrr bhop"
#define PLUGIN_VERSION "1.0"

new Handle:g_hBhopCookie;
new bool:g_bhopEnabled[MAXPLAYERS + 1];

public Plugin myinfo = {
    name = PLUGIN_NAME,
    author = "rawrr.cc",
    description = "Bunnyhop plugin with !bhop toggle, HUD, persistence, and admin filter",
    version = PLUGIN_VERSION,
    url = "https://steamcommunity.com/id/rawrrcc/"
};

public void OnPluginStart() {
    RegConsoleCmd("say", Command_Say);
    RegConsoleCmd("say_team", Command_Say);
    HookEvent("player_jump", OnPlayerJump);

    g_hBhopCookie = RegClientCookie("bhop_enabled", "Bhop toggle state", CookieAccess_Private);
}

public void OnClientPutInServer(int client) {
    g_bhopEnabled[client] = false;
}

public void OnClientCookiesCached(int client) {
    char value[8];
    GetClientCookie(client, g_hBhopCookie, value, sizeof(value));
    g_bhopEnabled[client] = (StrEqual(value, "1"));
}

public Action Command_Say(int client, int args) {
    if (!IsClientInGame(client)) return Plugin_Continue;

    char msg[192];
    GetCmdArgString(msg, sizeof(msg));

    if (StrContains(msg, "!bhop", false) != -1) {
        if (!CheckCommandAccess(client, "bhop_toggle", ADMFLAG_GENERIC)) {
            PrintToChat(client, "[BHOP] У вас немає прав для активації bunnyhop.");
            return Plugin_Handled;
        }

        g_bhopEnabled[client] = !g_bhopEnabled[client];
        SetClientCookie(client, g_hBhopCookie, g_bhopEnabled[client] ? "1" : "0");

        ShowHudMessage(client, g_bhopEnabled[client] ? "Bunnyhop УВІМКНЕНО" : "Bunnyhop ВИМКНЕНО");
        PrintToChat(client, "[BHOP] Bunnyhop %s", g_bhopEnabled[client] ? "увімкнено" : "вимкнено");

        return Plugin_Handled;
    }

    return Plugin_Continue;
}

public void OnPlayerJump(Event event, const char[] name, bool dontBroadcast) {
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (!IsClientInGame(client) || !g_bhopEnabled[client]) return;

    if (GetClientButtons(client) & IN_JUMP) {
        SetEntPropFloat(client, Prop_Send, "m_flStamina", 0.0);
        SetEntPropFloat(client, Prop_Data, "m_flVelocityModifier", 1.0);
    }
}

stock void ShowHudMessage(int client, const char[] message) {
    int channel = 4;
    ShowHudText(client, channel, message);
}