#include maps\_utility;
#include common_scripts\utility;

main()
{
	level.pause_remaining = 900;
	level.is_paused = false;
	level thread onPlayerConnect();
	level thread chatCommandListener();
}

onPlayerConnect()
{
	for(;;)
	{
		level waittill("connecting", player);
		player thread onPlayerSpawned();
	}
}

onPlayerSpawned()
{
	self endon("disconnect");

	for(;;)
	{
		self waittill("spawned_player");
		self iprintln("^3Type !pause in chat to pause the game");
	}
}

chatCommandListener()
{
	level endon("end_game");

	for(;;)
	{
		level waittill("say", message, player);
		message = tolower(message);
		args = strtok(message, " ");
		if(args.size == 0) continue;
		command = args[0];

		if(command == "!pause")
		{
			if(level.is_paused)
			{
				player iprintln("^1Game is already paused.");
				continue;
			}
			if(level.pause_remaining <= 0)
			{
				player iprintln("^1No pause time remaining.");
				continue;
			}
			level thread pauseGame();
			continue;
		}

		if(command == "!unpause")
		{
			if(!level.is_paused)
			{
				player iprintln("^1Game is not paused.");
				continue;
			}
			level.is_paused = false;
			player iprintln("^2Game unpaused");
			continue;
		}
	}
}

pauseGame()
{
	if(level.is_paused) return;
	level.is_paused = true;

	players = getPlayers();
	for(i = 0; i < players.size; i++)
	{
		players[i] iprintln("^2GAME PAUSED");
		players[i] freezeControls(true);
		players[i].health = 999999;
		players[i].maxhealth = 999999;
	}

	paused_start = GetTime();
	last_display_update = 0;
	for(;;)
	{
		wait 0.05;
		if(!level.is_paused) break;

		for(i = 0; i < players.size; i++)
		{
			players[i].health = 999999;
			players[i].maxhealth = 999999;
		}

		now = GetTime();
		elapsed = (now - paused_start) / 1000;

		if(elapsed >= level.pause_remaining)
		{
			level.pause_remaining = 0;
			level.is_paused = false;
			break;
		}

		level.pause_remaining = level.pause_remaining - elapsed;
		paused_start = now;

		last_display_update = last_display_update + elapsed;
		if(last_display_update >= 1)
		{
			last_display_update = 0;
			remaining = level.pause_remaining;
			mins = remaining / 60;
			secs = remaining - (mins * 60);
			for(i = 0; i < players.size; i++)
				players[i] iprintlnbold("^3Pause: " + mins + "m " + secs + "s");
		}
	}

	for(i = 0; i < players.size; i++)
	{
		players[i] iprintln("^2Game resumed");
		players[i] freezeControls(false);
		players[i] iprintlnbold("^2Invulnerable for 3 seconds");
	}

	wait 3;

	for(i = 0; i < players.size; i++)
	{
		players[i].health = 100;
		players[i].maxhealth = 100;
		players[i] iprintln("^7Invulnerability ended");
	}
}
