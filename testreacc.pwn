#include <a_samp>
#include <zcmd>

#define Loop(%0,%1) for(new %0 = 0; %0 != %1; %0++)
#define PREMIO_TEST 1000

forward Reactions();
forward EndReactions();


new
    Characters[][] =
    {
        "A","B","C","D","E","F","G","H","J","K","L","M",
        "N","O","P","Q","R","S","T","U","V","W","X","Y",
        "Z","a","b","c","d","e","f","g","h","i","j","k",
        "m","n","o","p","q","r","s","t","u","v","w","x",
        "y","z","0","1","2","3","4","5","6","7","8","9"
    },
    Chars[17] = "";

new end_reaction = 0;

// Timers
new autoTimer;       // Programa el próximo test automático
new autoEndTimer;    // Finaliza el test automático si nadie responde
new manualTimer;     // Finaliza el test manual


new bool:isManualTest = false;


public OnFilterScriptInit()
{
    autoTimer = SetTimer("Reactions", 60000, false); // 1 Minuto
    return 1;
}

public OnFilterScriptExit()
{
    KillTimer(autoTimer);
    return 1;
}


public OnPlayerText(playerid, text[])
{
    if(!strcmp(Chars, text, false) && end_reaction == 1)
    {
        new string13[148];
        format(string13, sizeof(string13), "~ Test: {6AE549}%s [ID:%d] {FFFFFF}ganó el test de reacción {6AE549}[Premio: $1.000 + 20 score]", pNameX(playerid), playerid);
        SendClientMessageToAll(-1, string13);

        GivePlayerMoney(playerid, PREMIO_TEST);
        SetPlayerScore(playerid, GetPlayerScore(playerid)+20);
        GameTextForPlayer(playerid,"~g~~h~Has ganado el ~n~~b~~h~Test",5000,3);

        format(Chars, sizeof Chars, "");
        end_reaction = 0;

		if(isManualTest) {
		    KillTimer(manualTimer);
		    isManualTest = false;
		} else {
		    KillTimer(autoEndTimer);
		    autoTimer = SetTimer("Reactions", 150000, false); // Próximo test en 3 min (2:30 minutos por desfase)
		}

        return 0;
    }
    return 1;
}



CMD:test(playerid, params[])
{
    if(!IsPlayerAdmin(playerid))
    return SendClientMessage(playerid, 0xFF0000FF, "* Error: {FFFFFF}No tienes permiso para esto!");

    if(isnull(params)) return SendClientMessage(playerid, -1, "* Uso: {FFFF00}/test {FFFFFF}[Texto]");

    format(Chars, sizeof(Chars), "%s", params);

    new string[256];
    format(string, sizeof(string), "~ Test: El primero que escriba {6AE549}%s{FFFFFF} gana [$1.000 + 20 Score]", Chars);
    SendClientMessageToAll(-1, string);

    end_reaction = 1;
    isManualTest = true;

    manualTimer = SetTimer("EndReactions", 50000, false); // 50 segundos
    return 1;
}


public Reactions()
{
    new string[256];
    new xLength = 10;

    format(Chars, sizeof(Chars), "");
    Loop(x, xLength) format(Chars, sizeof(Chars), "%s%s", Chars, Characters[random(sizeof(Characters))][0]);

    format(string, sizeof(string), "~ Test: El primero que escriba {6AE549}%s{FFFFFF} gana [$1.000 + 20 Score]", Chars);
    SendClientMessageToAll(-1, string);

    end_reaction = 1;
    autoEndTimer = SetTimer("EndReactions", 60000, false); // 1 minuto para finalizar
    return 1;
}


public EndReactions()
{
    if(isManualTest)
    {
        SendClientMessageToAll(-1, "~ Test: Nadie gano el concurso, otro comenzará en 3 minutos."); // Manual - (CMD)
        KillTimer(manualTimer);
        isManualTest = false;
    }
    else
    {
        SendClientMessageToAll(-1, "~ Test: Nadie gano el concurso, otro comenzará en 3 minutos."); // Automatico
        KillTimer(autoEndTimer);
        autoTimer = SetTimer("Reactions", 150000, false); // 2:30 minutos por desfase
    }

    end_reaction = 0;
    return 1;
}

stock pNameX(playerid)
{
    static name[MAX_PLAYER_NAME];
    GetPlayerName(playerid, name, sizeof(name));
    return name;
}
