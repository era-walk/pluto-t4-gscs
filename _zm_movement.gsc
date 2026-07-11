#include maps\_utility;
#include common_scripts\utility;

main()
{
	level thread onPlayerConnect();
}

onPlayerConnect()
{
	for(;;)
	{
		level waittill("connected", player);
		player thread onPlayerSpawned();
	}
}

onPlayerSpawned()
{
	self endon("disconnect");
	level endon("end_game");

	self notifyOnPlayerCommand("jump_down", "+gostand");
	self notifyOnPlayerCommand("sprint_down", "+breath_sprint");
	self notifyOnPlayerCommand("sprint_up", "-breath_sprint");

	for(;;)
	{
		self waittill("spawned_player");

		self allowStand(1);
		self allowCrouch(1);
		self allowProne(1);
		self.jump_pending = 0;
		self.jump_buffered = 0;
		self.slide_cancel_pending = 0;
		self.is_sliding = 0;
		self.slide_used = 0;
		self.sprinting = 0;

		self thread jumpListener();
		self thread sprintListener();
		self thread movement();
	}
}

jumpListener()
{
	self endon("disconnect");
	level endon("end_game");

	for(;;)
	{
		self waittill("jump_down");
		vel = self getVelocity();
		if(self isOnGround())
			self.slide_cancel_pending = 1;
		else if(vel[2] < -100)
			self.jump_pending = 1;
	}
}

sprintListener()
{
	self endon("disconnect");
	level endon("end_game");

	for(;;)
	{
		self waittill("sprint_down");
		self.sprinting = 1;
		self waittill("sprint_up");
		self.sprinting = 0;
	}
}

movement()
{
	self endon("disconnect");
	level endon("end_game");

	last_stance = self getStance();
	was_on_ground = self isOnGround();

	for(;;)
	{
		wait 0.05;

		cur_stance = self getStance();
		now_on_ground = self isOnGround();

		// ===== SLIDE CANCEL =====
		if(self.slide_cancel_pending)
		{
			self.slide_cancel_pending = 0;
			if(self.is_sliding)
			{
				self.is_sliding = 0;
				self setStance("stand");
			}
		}

		// ===== BHOP BUFFER: jump key while airborne + falling =====
		if(self.jump_pending)
		{
			self.jump_pending = 0;
			if(!was_on_ground)
				self.jump_buffered = 1;
		}

		// ===== SLIDE START: crouch entry while sprinting =====
		vel = self getVelocity();
		horz_speed = Length((vel[0], vel[1], 0));

		if(cur_stance == "crouch" && last_stance != "crouch" && (self.sprinting || horz_speed > 220) && !self.is_sliding && !self.slide_used)
		{
			if(horz_speed > 50 && self isOnGround() && last_stance != "prone")
			{
				forward = anglesToForward(self getPlayerAngles());
				vel_dir = VectorNormalize((vel[0], vel[1], 0));

				if(vel_dir[0] * forward[0] + vel_dir[1] * forward[1] > 0.3)
				{
					self setOrigin(self.origin + (0, 0, 5));
					self.is_sliding = 1;
					self.slide_used = 1;

					for(i = 0; i < 5 && self.is_sliding; i++)
					{
						slide_speed = 500 - (i * 20);
						self setVelocity((vel_dir[0] * slide_speed, vel_dir[1] * slide_speed, 0));
						wait 0.01;

						if(self.jump_pending || self getStance() == "stand")
						{
							self.jump_pending = 0;
							self.is_sliding = 0;
						}
					}

					if(self.is_sliding)
					{
						self.is_sliding = 0;
						self setStance("stand");
					}
				}
			}
		}

		if(cur_stance == "stand" && last_stance != "stand")
			self.slide_used = 0;

		// ===== BHOP BOOST: landing with buffered jump =====
		if(self.jump_buffered && !was_on_ground && now_on_ground)
		{
			self.jump_buffered = 0;
			vel = self getVelocity();
			self setOrigin(self.origin + (0, 0, 3));
			self setVelocity((vel[0] * 1.35, vel[1] * 1.35, 135));
			wait 0.01;
			vel = self getVelocity();
			self setVelocity((vel[0] * 1.35, vel[1] * 1.35, 135));
		}

		last_stance = cur_stance;
		was_on_ground = now_on_ground;
	}
}
