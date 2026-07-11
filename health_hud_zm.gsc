#include maps\_utility;
#include common_scripts\utility;

init()
{
	thread onConnect();
}

onConnect()
{
	for(;;)
	{
		level waittill( "connecting", player );
		player thread health_hud();
	}
}

health_hud()
{
	self endon( "disconnect" );

	health_num = newClientHudElem(self);
	health_num.horzAlign = "center";
	health_num.vertAlign = "bottom";
	health_num.alignX = "center";
	health_num.alignY = "bottom";
	health_num.y = -22;
	health_num.x = -1;
	health_num.foreground = 1;
	health_num.fontscale = 8;
	health_num.alpha = 1;
	health_num.color = ( 0.49, 0, 0 );

	health_label = newClientHudElem(self);
	health_label.horzAlign = "center";
	health_label.vertAlign = "bottom";
	health_label.alignX = "center";
	health_label.alignY = "bottom";
	health_label.y = -5;
	health_label.x = -1;
	health_label.foreground = 1;
	health_label.fontscale = 8;
	health_label.alpha = 1;
	health_label setText("Health");

	zombie_label = newClientHudElem(self);
	zombie_label.horzAlign = "center";
	zombie_label.vertAlign = "top";
	zombie_label.alignX = "center";
	zombie_label.alignY = "top";
	zombie_label.y = 5;
	zombie_label.x = -1;
	zombie_label.foreground = 1;
	zombie_label.fontscale = 8;
	zombie_label.alpha = 1;
	zombie_label.color = ( 1, 1, 1 );
	zombie_label setText("Zombies");

	zombie_count_hud = newClientHudElem(self);
	zombie_count_hud.horzAlign = "center";
	zombie_count_hud.vertAlign = "top";
	zombie_count_hud.alignX = "center";
	zombie_count_hud.alignY = "top";
	zombie_count_hud.y = 22;
	zombie_count_hud.x = -1;
	zombie_count_hud.foreground = 1;
	zombie_count_hud.fontscale = 8;
	zombie_count_hud.alpha = 1;
	zombie_count_hud.color = ( 0.49, 0, 0 );

	while(1)
	{
		health_num SetValue(self.health);

		zombie_count = 0;
		zombies = GetAIArray("axis");
		for(i = 0; i < zombies.size; i++)
		{
			if(isDefined(zombies[i]) && zombies[i].health > 0)
				zombie_count++;
		}

		zombie_count_hud SetValue(zombie_count);
		wait 0.05;
	}
}
