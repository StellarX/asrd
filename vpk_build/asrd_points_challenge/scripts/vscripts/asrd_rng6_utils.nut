
alreadyUsedNodeIDs <- []

function valInArr(arr, val)
{
	for (local i = 0; i < arr.len(); i++) 
	{
        if (arr[i] == val) {
            return true
        }
    }
	return false
}

function FarFromSpawnOrTeleport( vecNodePos, nDistanceSqr = 4000000 )
{
	local hStart = null;
	while ( hStart = Entities.FindByClassname( hStart, "info_player_start" ) )
		if ( ( vecNodePos - hStart.GetOrigin() ).LengthSqr() < nDistanceSqr )
			return false;

	if (mapName != "survival_desert")
	{
		local hTeleport = null;
		while ( hTeleport = Entities.FindByClassname( hTeleport, "info_teleport_destination" ) )
			if ( ( vecNodePos - hTeleport.GetOrigin() ).LengthSqr() < nDistanceSqr )
				return false;
	}

	// special check for very special maps
	if (mapName == "rd-ad1_newbeginning")
	{
		if ( ( vecNodePos - Vector(-1288, -1664, 1480) ).LengthSqr() < nDistanceSqr )
				return false;
	}
	else if (mapName == "rd-ad2_anomaly")
	{
		if ( ( vecNodePos - Vector(-3624, -5320, 552) ).LengthSqr() < nDistanceSqr )
				return false;
	}
			
	return true;
}

function ValidSpawnPointRng(node_id, vecNodePos, nDistanceSqr = 4000000)
{
	if (FarFromSpawnOrTeleport(vecNodePos, nDistanceSqr))
	{
		if ( !valInArr (alreadyUsedNodeIDs, node_id) )
		{
			alreadyUsedNodeIDs.append(node_id)
			return true
		}
	}
	
	return false
}

function SpawnGreyCrate(vecPos, vecAngles)
{
	local box = Entities.CreateByClassname( "prop_physics_override" );
	box.SetModel("models/swarmprops/barrelsandcrates/metalcrate2mesh.mdl");
	box.SetOrigin( vecPos );
	box.SetAnglesVector( vecAngles );
	NetProps.SetPropInt( box, "m_spawnflags", 11 );
	box.Spawn();
	box.Activate();
}

function SpawnGreenCrate(vecPos, vecAngles)
{
	local box = Entities.CreateByClassname( "prop_physics_override" );
	box.SetModel("models/swarm/crates/crate003.mdl");
	box.SetOrigin( vecPos );
	box.SetAnglesVector( vecAngles );
	NetProps.SetPropInt( box, "m_spawnflags", 11 );
	box.Spawn();
	box.Activate();
}

function SpawnWoodCrate(vecPos)
{
	local crate = Entities.CreateByClassname( "prop_physics" );
	crate.SetModel("models/props/crates/supplycrate.mdl");
	crate.SetOrigin( vecPos );
	crate.SetAngles( RandomFloat(10, 350), RandomFloat(10, 350), RandomFloat(10, 350))
	crate.Spawn();
	crate.Activate();
	//printl("SPAWNED A WOOD CRATE");
}

function ApplyStandartAsbiSettings()
{
	Convars.SetValue( "asw_batch_interval", 3 );
	Convars.SetValue( "asw_realistic_death_chatter", 1 );
	Convars.SetValue( "asw_marine_ff", 2 );
	Convars.SetValue( "asw_marine_ff_dmg_base", 3 );
	Convars.SetValue( "asw_custom_skill_points", 0 );
	Convars.SetValue( "asw_marine_death_cam_slowdown", 0 );
	Convars.SetValue( "asw_marine_death_protection", 0 );
	Convars.SetValue( "asw_marine_collision", 1 );
	Convars.SetValue( "asw_horde_override", 1 );
	Convars.SetValue( "asw_wanderer_override", 1 );
	Convars.SetValue( "asw_marine_time_until_ignite", 0 );
	Convars.SetValue( "rd_marine_ignite_immediately", 1 );
	Convars.SetValue( "asw_marine_burn_time_easy", 60 );
	Convars.SetValue( "asw_marine_burn_time_normal", 60 );
	Convars.SetValue( "asw_marine_burn_time_hard", 60 );
	Convars.SetValue( "asw_marine_burn_time_insane", 60 );

	if ( Convars.GetFloat( "asw_skill" ) == 1 ) { // easy
		Convars.SetValue( "asw_marine_speed_scale_easy", 0.96 );
		Convars.SetValue( "asw_alien_speed_scale_easy", 0.7 );
		Convars.SetValue( "asw_horde_interval_min", 10 );
		Convars.SetValue( "asw_horde_interval_max", 30 );
		Convars.SetValue( "asw_director_peak_min_time", 2 );
		Convars.SetValue( "asw_director_peak_max_time", 4 );
		Convars.SetValue( "asw_director_relaxed_min_time", 15 );
		Convars.SetValue( "asw_director_relaxed_max_time", 30 );
	} else if ( Convars.GetFloat( "asw_skill" ) == 2 ) { // normal
		Convars.SetValue( "asw_marine_speed_scale_normal", 1.0 );
		Convars.SetValue( "asw_alien_speed_scale_normal", 1.0 );
		Convars.SetValue( "asw_horde_interval_min", 15 );
		Convars.SetValue( "asw_horde_interval_max", 60 );
		Convars.SetValue( "asw_director_peak_min_time", 2 );
		Convars.SetValue( "asw_director_peak_max_time", 4 );
		Convars.SetValue( "asw_director_relaxed_min_time", 15 );
		Convars.SetValue( "asw_director_relaxed_max_time", 30 );
	} else if ( Convars.GetFloat( "asw_skill" ) == 3 ) { // hard
		Convars.SetValue( "asw_marine_speed_scale_hard", 1.024 );
		Convars.SetValue( "asw_alien_speed_scale_hard", 1.7 );
		Convars.SetValue( "asw_horde_interval_min", 15 );
		Convars.SetValue( "asw_horde_interval_max", 120 );
		Convars.SetValue( "asw_director_peak_min_time", 2 );
		Convars.SetValue( "asw_director_peak_max_time", 4 );
		Convars.SetValue( "asw_director_relaxed_min_time", 15 );
		Convars.SetValue( "asw_director_relaxed_max_time", 30 );
		
		Convars.SetValue( "asw_drone_acceleration", 5 );
	} else if ( Convars.GetFloat( "asw_skill" ) == 4 ) { // insane
		Convars.SetValue( "asw_marine_speed_scale_insane", 1.048 );
		Convars.SetValue( "asw_alien_speed_scale_insane", 1.8 );
		Convars.SetValue( "asw_horde_interval_min", 15 );
		Convars.SetValue( "asw_horde_interval_max", 80 );
		Convars.SetValue( "asw_director_peak_min_time", 2 );
		Convars.SetValue( "asw_director_peak_max_time", 4 );
		Convars.SetValue( "asw_director_relaxed_min_time", 15 );
		Convars.SetValue( "asw_director_relaxed_max_time", 30 );	
		
		Convars.SetValue( "asw_drone_acceleration", 9 );
	} else if ( Convars.GetFloat( "asw_skill" ) == 5 ) { // brutal
		Convars.SetValue( "asw_marine_speed_scale_insane", 1.048 );
		Convars.SetValue( "asw_alien_speed_scale_insane", 1.9 );
		Convars.SetValue( "asw_horde_interval_min", 15 );
		Convars.SetValue( "asw_horde_interval_max", 60 );
		Convars.SetValue( "asw_director_peak_min_time", 2 );
		Convars.SetValue( "asw_director_peak_max_time", 4 );
		Convars.SetValue( "asw_director_relaxed_min_time", 10 );
		Convars.SetValue( "asw_director_relaxed_max_time", 30 );
		
		Convars.SetValue( "asw_drone_acceleration", 10 );
	}
}

function DisableNodeLinkNearPos(vecPos)
{
	//printl("COMPARING TO COORDS" + vecPos);
	nodelink <- null;
	while ( ( nodelink = Entities.FindByClassname( nodelink, "info_node_link" ) ) != null ) 
	{
		//printl("FOUND NODELINK " + nodelink.GetOrigin());		
		if (vecPos.x - nodelink.GetOrigin().x < 2 && vecPos.x - nodelink.GetOrigin().x > -2 &&
			vecPos.y - nodelink.GetOrigin().y < 2 && vecPos.y - nodelink.GetOrigin().y > -2 && 
			vecPos.z - nodelink.GetOrigin().z < 2 && vecPos.z - nodelink.GetOrigin().z > -2)
		{
			EntFireByHandle(nodelink, "TurnOff", "", 0, null, null);
			//printl("NODELINK DISABLED");
		}
	}
}

function DeleteSlomo()
{
	local slomo = Entities.FindByClassname(0, "env_slomo");
	if (slomo)
	{
		//printl("Found slomo entity");
		slomo.Destroy();
	}
}

function SpawnPathBlocks(mapName)
{
	Entities.First().PrecacheModel("models/swarm/crates/crate003.mdl");	// green crate
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/metalcrate2mesh.mdl");	// grey crate
	Entities.First().PrecacheModel("models/props/crates/container01.mdl");	// big transport container
	
	if (mapName == "asi-jac1-landingbay_01")
	{
		if (60 > RandomInt(0, 100))
		{
			local box = Entities.CreateByClassname( "prop_physics_override" );
			box.SetModel("models/swarm/crates/crate003.mdl");
			box.SetOrigin( Vector(-6482, -5953, 937) );	// first hack door, right one
			box.SetAngles( 0, 358, 0);
			NetProps.SetPropInt( box, "m_spawnflags", 11 );
			box.Spawn();
			box.Activate();
		}
		
		if (60 > RandomInt(0, 100))
		{
			local box = Entities.CreateByClassname( "prop_physics_override" );
			box.SetModel("models/swarmprops/barrelsandcrates/metalcrate2mesh.mdl");
			box.SetOrigin( Vector(-6740, -4286, 904) );	// near 2 harvesters right door block
			box.SetAngles( 0, 90, 0);
			NetProps.SetPropInt( box, "m_spawnflags", 11 );
			box.Spawn();
			box.Activate();
			
			if (60 > RandomInt(0, 100))
			{
				SpawnGreyCrate(Vector(-7011, -4368, 931), Vector(0, 301, -28.5));
			}
			else
			{
				SpawnGreyCrate(Vector(-7539, -4465, 907), Vector(0, 348, 0));	// blocks left door near 2 harvesters 
			}
		}	
		
		if (60 > RandomInt(0, 100))
		{
			local box = Entities.CreateByClassname( "prop_physics_override" );
			box.SetModel("models/swarmprops/barrelsandcrates/metalcrate2mesh.mdl");
			box.SetOrigin( Vector(-7056, -2229, 925) );	// furthest weld door block
			box.SetAngles( 0, 2, 0);
			//NetProps.SetPropInt( box, "m_nSolidType", 6 );	// Use VPhysics
			NetProps.SetPropInt( box, "m_spawnflags", 11 );
			box.Spawn();
			box.Activate();
			//EntFireByHandle(box, "EnableCollision", "", 0, null, null);
		}
	}
	else if (mapName == "asi-jac2-deima")
	{
		if (60 > RandomInt(0, 100))
		{
			local box = Entities.CreateByClassname( "prop_physics_override" );
			box.SetModel("models/props/crates/container01.mdl");
			box.SetOrigin( Vector(-1018, 1192, -67) );	// container blocking main path
			box.SetAngles( 0, 263, 1.5);
			NetProps.SetPropInt( box, "m_spawnflags", 11 );
			box.Spawn();
			box.Activate();
			
			box = Entities.CreateByClassname( "prop_physics_override" );
			box.SetModel("models/swarmprops/barrelsandcrates/metalcrate2mesh.mdl");
			box.SetOrigin( Vector(-1253, 1198, -47) );
			box.SetAngles( 8, 2.5, 0.35 );
			NetProps.SetPropInt( box, "m_spawnflags", 11 );
			box.Spawn();
			box.Activate();
			
			// unweld door 
			//local sealedDoor = Entities.FindByName(null, "Sealed_door");
			//NetProps.SetPropInt( sealedDoor, "m_flCurrentSealTime", 0 );	// doesn't work
			EntFire("Sealed_door", "Kill", "");	

			EntFire("trigger_spawnshorter_path", "Enable", "");	
		}
	}
	else if (mapName == "asi-jac3-rydberg")
	{
		if (60 > RandomInt(0, 100))
		{
			SpawnGreyCrate(Vector(-1986, -3323, 673), Vector(0, 307, 0));
		}
		
		if (60 > RandomInt(0, 100))
		{
			SpawnGreyCrate(Vector(-1278, -2365, 639), Vector(0, 307, 0));
			SpawnGreyCrate(Vector(-1168, -2405, 639), Vector(0, 231, 0));
		}
		
		if (60 > RandomInt(0, 100))
		{
			SpawnGreyCrate(Vector(-1293, -1799, 640), Vector(0, 231, 0));
			SpawnGreyCrate(Vector(-1231, -1734, 673), Vector(-4.74243, 151.489, 24.0645));
		}
	}
	else if (mapName == "asi-jac4-residential")
	{
		if (60 > RandomInt(0, 100))
		{
			SpawnGreyCrate(Vector(-1732, -6112, -24), Vector(0, 277, 0));
		}
		
		if (60 > RandomInt(0, 100))
		{
			SpawnGreyCrate(Vector(-2008, -5925, -7), Vector(0, 301, -28.5));	// blocks stairs to left
		}
	}
	else if (mapName == "asi-jac6-sewerjunction")
	{
		if (60 > RandomInt(0, 100))
		{
			SpawnGreyCrate(Vector(329, -138, -516), Vector(0, 227, 0));
		}
	}
	else if (mapName == "rd-ocs1storagefacility")
	{
		if (60 > RandomInt(0, 100))
		{
			SpawnGreyCrate(Vector(800, -362, -394), Vector(-34.5, 76, 0));	// blocks right path
		}
	}
	else if (mapName == "rd-par5crucial_point")
	{
		if (60 > RandomInt(0, 100))
		{
			SpawnGreyCrate(Vector(-8163, -1194, -31), Vector(0, 8.5, 0));	// blocks right path
		}
		
		if (60 > RandomInt(0, 100))
		{
			SpawnGreenCrate(Vector(-8245, 930, -130), Vector(0, 343, 0));	
		}
	}
	else if (mapName == "dc4-fight_and_flight")
	{
		decontamination_finish_relay <- null;
		decontamination_finish_relay = Entities.FindByName( null, "decontamination_finish_relay" )
		EntityOutputs.AddOutput(decontamination_finish_relay, "OnTrigger", "airlock_block2", "Disable", "", 0, 1);

		EntityOutputs.AddOutput(decontamination_finish_relay, "OnTrigger", "decon_door2", "Kill", "", 0, 1);
	}
}

function PrecacheEverything()
{
	Entities.First().PrecacheModel("models/props/crates/supplycrate.mdl");	// grey wood crate, destructible
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/swarm_toxicbarrelmesh.mdl");
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/cardbox1breakable.mdl")
	Entities.First().PrecacheModel("models/aliens/egg/egg.mdl")
	Entities.First().PrecacheModel("models/aliens/egg/egggib_1.mdl")
	Entities.First().PrecacheModel("models/aliens/egg/egggib_2.mdl")
	Entities.First().PrecacheModel("models/aliens/egg/egggib_3.mdl")
	Entities.First().PrecacheModel("models/swarmprops/Nature/BreakableRockMesh1.mdl")
	Entities.First().PrecacheModel("models/swarmprops/Nature/BreakableRockMesh2.mdl")
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/cardbox1breakable03.mdl")
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/cardbox1breakable07.mdl")
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/cardbox1breakable01.mdl")
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/cardbox1breakable02.mdl")
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/cardbox1breakable04.mdl")
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/cardbox1breakable05.mdl")
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/cardbox1breakable06.mdl")
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/cardbox1breakable08.mdl")
	Entities.First().PrecacheModel("models/swarmprops/barrelsandcrates/cardbox1breakable09.mdl")
	Entities.First().PrecacheModel("models/aliens/biomass/biomassl.mdl");
	Entities.First().PrecacheModel("models/props/crates/containerload.mdl");
	Entities.First().PrecacheModel("models/env/ryberg/outside/outsidemanhole_lid/outsidemanhole_lid.mdl")
	Entities.First().PrecacheSoundScript("asw.timor.boulderExplode")
	
	Entities.First().PrecacheModel("sprites/light_glow03.vmt")
	

	PrecacheParticleSystem("timor_rock_explosion");
	PrecacheParticleSystem("powerup_chemical_bullets");
}

function SpawnRandomExplosiveBarrels(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		
		if (ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_MEDIUMBIG ) ))
		{
			local barrel = Entities.CreateByClassname( "asw_barrel_explosive" );
			barrel.SetOrigin( InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 300.0) );
			barrel.SetAngles( RandomFloat(10, 350), RandomFloat(10, 350), RandomFloat(10, 350))
			barrel.SetName( "info_node_barrelspawn_" + i );
			barrel.Spawn();
			i++;
		}
	}
}

function SpawnRandomPhysExplosiveBarrels(numToSpawn, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < numToSpawn && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
		
		num_tries++;
		
		if (ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_MEDIUMBIG ) ))
		{
			local barrel = Entities.CreateByClassname( "prop_physics" );
			barrel.SetModel("models/swarmprops/barrelsandcrates/swarm_toxicbarrelmesh.mdl");
			NetProps.SetPropInt( barrel, "m_spawnflags", 32768 );
			barrel.SetOrigin( InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 300.0) );
			barrel.SetAngles( RandomFloat(10, 350), RandomFloat(10, 350), RandomFloat(10, 350))
			barrel.SetName( "info_node_barrelspawn_" + i );
			barrel.Spawn();
			barrel.Activate();
			i++;
		}
	}
}

// spawns red or yellow(random) explosive barrel and specified pos
function SpawnRandomBarrel(pos)
{
	if (50 < RandomInt(0, 100)) // spawn red
	{
		local barrel = Entities.CreateByClassname( "asw_barrel_explosive" );
		barrel.SetOrigin( pos );
		barrel.SetAngles( RandomFloat(10, 350), RandomFloat(10, 350), RandomFloat(10, 350))
		//barrel.SetName( "info_node_barrelspawn_" + i );
		barrel.Spawn();
	}
	else						// spawn yellow
	{
		local barrel = Entities.CreateByClassname( "prop_physics" );
		barrel.SetModel("models/swarmprops/barrelsandcrates/swarm_toxicbarrelmesh.mdl");
		NetProps.SetPropInt( barrel, "m_spawnflags", 32768 );
		barrel.SetOrigin( pos );
		barrel.SetAngles( RandomFloat(10, 350), RandomFloat(10, 350), RandomFloat(10, 350))
		//barrel.SetName( "info_node_barrelspawn_" + i );
		barrel.Spawn();
		barrel.Activate();
	}	
}

function SpawnToxicBarrel(pos)
{
	local barrel = Entities.CreateByClassname( "asw_barrel_radioactive" );
	barrel.SetOrigin( pos );
	barrel.SetAngles( RandomFloat(10, 350), RandomFloat(10, 350), RandomFloat(10, 350))
	//barrel.SetName( "info_node_barrelspawn_" + i );
	barrel.Spawn();
}

function SpawnBarrelPacks(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		
		if (ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_MEDIUMBIG ) ))
		{
			SpawnRandomBarrel(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 30));
			SpawnRandomBarrel(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 85));
			SpawnRandomBarrel(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 140));
			i++;
		}
	}
}

function SpawnRandomToxicBarrelPacks(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		
		if (ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_MEDIUMBIG ) ))
		{
			SpawnToxicBarrel(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 30));
			SpawnToxicBarrel(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 85));
			i++;
		}
	}
}

function SpawnWoodCrate(vecPos)
{
	local crate = Entities.CreateByClassname( "prop_physics" );
	crate.SetModel("models/props/crates/supplycrate.mdl");
	crate.SetOrigin( vecPos );
	crate.SetAngles( RandomFloat(10, 350), RandomFloat(10, 350), RandomFloat(10, 350))
	crate.Spawn();
	crate.Activate();
	//printl("SPAWNED A WOOD CRATE");
}

function SpawnRandomWoodCratePacks(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		
		if (ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_MEDIUMBIG ) ))
		{
			SpawnWoodCrate(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 85));
			SpawnWoodCrate(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 170));
			SpawnWoodCrate(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 255));
			i++;
		}
	}
}

function SpawnPaperBox(vecPos)
{
	local crate = Entities.CreateByClassname( "prop_physics" );
	crate.SetModel("models/swarmprops/barrelsandcrates/cardbox1breakable.mdl");
	crate.SetOrigin( vecPos );
	crate.SetAngles( RandomFloat(10, 350), RandomFloat(10, 350), RandomFloat(10, 350))
	crate.Spawn();
	crate.Activate();
	//printl("SPAWNED A WOOD CRATE");
}

function SpawnRandomPaperBoxPacks(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		
		if (ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_MEDIUMBIG ) ))
		{
			SpawnPaperBox(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 85));
			SpawnPaperBox(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 170));
			SpawnPaperBox(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 255));
			i++;
		}
	}
}

function SpawnLaserableRock(vecPos)
{
	local crate = Entities.CreateByClassname( "asw_prop_laserable" );
	if (50 < RandomInt(0, 100)) // spawn red
	{
		crate.SetModel("models/swarmprops/Nature/BreakableRockMesh1.mdl");
	}
	else
	{
		crate.SetModel("models/swarmprops/Nature/BreakableRockMesh2.mdl");
	}
	NetProps.SetPropString( crate, "m_Key_BreakEffect", "timor_rock_explosion" );
	NetProps.SetPropString( crate, "m_Key_BreakSound", "asw.timor.boulderExplode" );
	
	crate.SetOrigin( vecPos );
	crate.SetAngles( RandomFloat(10, 350), RandomFloat(10, 350), RandomFloat(10, 350))
	crate.Spawn();
	crate.Activate();
	//printl("SPAWNED A WOOD CRATE");
}

function SpawnRandomLaserableRocks(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		
		if (ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_MEDIUMBIG ) ))
		{
			SpawnLaserableRock(InfoNodes.GetNodeOrigin( node_id ) + Vector(0, 0, 255));
			i++;
		}
	}
}

function SpawnRandomDroneCrowds(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;

		if (ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_MEDIUMBIG ) ))
		{
			Director.SpawnAlienBatch("asw_drone", RandomInt(4, 8), InfoNodes.GetNodePosition( node_id, HULL_WIDE_SHORT ) + Vector(RandomFloat(0, 50), RandomFloat(0, 50), RandomFloat(0, 50)), Vector( 0, 0, 0 ) );
			i++;
		}
	}
}

function SpawnRandomAlienCrowds(alienClass, minAliens, maxAliens, numCrowds, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < numCrowds && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;

		local vecSpawn = InfoNodes.GetNodePosition( node_id, HULL_LARGE_CENTERED ) + Vector( 0, 0, 4 );
		
		if (ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_LARGE_CENTERED ) ))
		{
			local alienhandle = Director.SpawnAlienAt(alienClass, vecSpawn, Vector( 0, 0, 0 ) );
			if (alienhandle)
			{
				alienhandle.ClearOrders();
				NetProps.SetPropInt( alienhandle, "m_AlienOrders", 0 );	// Spread then hibernate
			}
			else
			{
				//printl("Failed to spawn parasite");
			}
			
			alienhandle = Director.SpawnAlienAt(alienClass, vecSpawn + Vector(50, 0, 0), Vector( 0, 0, 0 ) );
			if (alienhandle)
			{
				alienhandle.ClearOrders();
				NetProps.SetPropInt( alienhandle, "m_AlienOrders", 0 );	// Spread then hibernate
			}
			
			alienhandle = Director.SpawnAlienAt(alienClass, vecSpawn - Vector(50, 0, 0), Vector( 0, 0, 0 ) );
			if (alienhandle)
			{
				alienhandle.ClearOrders();
				NetProps.SetPropInt( alienhandle, "m_AlienOrders", 0 );	// Spread then hibernate
			}
			
			i++;
		}
	}
}

function SpawnRandomUberCrowds(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		// printl("NODE ID = " + node_id);
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		
		local vecSpawn = InfoNodes.GetNodePosition( node_id, HULL_MEDIUMBIG ) + Vector( 0, 0, 4 );
		if (ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_MEDIUMBIG ) ) && Director.ValidSpawnPoint(vecSpawn, Vector(-28,-22, -10), Vector(16, 21, 22)))
		{
			//printl("SPAWNING UBER CROWD");
			local alienhandle = Director.SpawnAlienAt("asw_drone_uber", vecSpawn, Vector( 0, 0, 0 ) );
			if (alienhandle)
			{
				alienhandle.ClearOrders();
				NetProps.SetPropInt( alienhandle, "m_AlienOrders", 0 );	// Spread then hibernate
			}
			else
			{
				//printl("Failed to spawn parasite");
			}
			
			alienhandle = Director.SpawnAlienAt("asw_drone_uber", vecSpawn, Vector( 0, 0, 0 ) );
			if (alienhandle)
			{
				alienhandle.ClearOrders();
				NetProps.SetPropInt( alienhandle, "m_AlienOrders", 0 );	// Spread then hibernate
			}
			
			alienhandle = Director.SpawnAlienAt("asw_drone_uber", vecSpawn, Vector( 0, 0, 0 ) );
			if (alienhandle)
			{
				alienhandle.ClearOrders();
				NetProps.SetPropInt( alienhandle, "m_AlienOrders", 0 );	// Spread then hibernate
			}
			
			i++;
		}
		num_tries++;
	}
}

function SpawnRandomParasiteCrowds(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		
		local vecSpawn = InfoNodes.GetNodePosition( node_id, HULL_TINY ) + Vector( 0, 0, 12 ); // + 12 units higher for parasites
		if ( ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_TINY ) ) && Director.ValidSpawnPoint(vecSpawn, Vector(-28,-22, -10), Vector(16, 21, 22)))
		{
			local num_para = RandomInt(4, 10);
			for (local k = 0; k < num_para; ++k)
			{
				local alienhandle = Director.SpawnAlienAt("asw_parasite", vecSpawn, Vector( 0, 0, 0 ) );
				if (alienhandle)
				{
					alienhandle.ClearOrders();
					NetProps.SetPropInt( alienhandle, "m_AlienOrders", 0 );	// Spread then hibernate
					//printl("Spawned parasite");
				}
				else
				{
					//printl("Failed to spawn parasite");
				}
			}
			//Director.SpawnAlienBatch("asw_parasite", RandomInt(4, 10), InfoNodes.GetNodePosition( node_id, HULL_TINY ), Vector( 0, 0, 0 ) );
			i++;
		}
	}
}

function SpawnRandomXenomiteCrowds(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		
		local vecSpawn = InfoNodes.GetNodePosition( node_id, HULL_TINY ) + Vector( 0, 0, 12 ); // + 12 units higher for parasites
		if (ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_MEDIUMBIG ) ) && Director.ValidSpawnPoint(vecSpawn, Vector(-28,-22, -10), Vector(16, 21, 22)))
		{
			local num_para = RandomInt(4, 10);
			for (local k = 0; k < num_para; ++k)
			{
				local alienhandle = Director.SpawnAlienAt("asw_parasite_defanged", vecSpawn, Vector( 0, 0, 0 ) );
				if (alienhandle)
				{
					alienhandle.ClearOrders();
					NetProps.SetPropInt( alienhandle, "m_AlienOrders", 0 );	// Spread then hibernate
					NetProps.SetPropFloat( alienhandle, "m_fSuicideTime", 1200 ); // increase suicide timer from 30 to 1200 = 20 minutes
					//printl("Spawned xenomite");				
				}
				else
				{
					//printl("Failed to spawn xenomite");
				}
			}
			//Director.SpawnAlienBatch("asw_parasite_defanged", RandomInt(4, 10), InfoNodes.GetNodePosition( node_id, HULL_WIDE_SHORT ) + Vector(RandomFloat(0, 50), RandomFloat(0, 50), RandomFloat(0, 50)), Vector( 0, 0, 0 ) );
			i++;
		}
	}
}

function SpawnRandomFires(num, maxTries)
{
	// spawn random fires
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;

		if ( ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_TINY ) ) )
		{
			local fire = StartFire( InfoNodes.GetNodePosition( node_id, HULL_TINY ), 60, 13 );
			i++;
		}
	}
}

function SpawnRandomAmmo(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		

		if ( ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_TINY ) ) )
		{
			local extraItem = Entities.CreateByClassname( "asw_ammo_drop" );
			extraItem.SetOrigin( InfoNodes.GetNodePosition( node_id, HULL_TINY ) );
			extraItem.Spawn();
			
			i++;
		}
	}
}

function SpawnRandomEggs(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		
		if ( ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_TINY ) ) )
		{
			local extraItem = Entities.CreateByClassname( "asw_egg" );
			extraItem.SetOrigin( InfoNodes.GetNodePosition( node_id, HULL_TINY ) );
			extraItem.Spawn();
			
			i++;
		}
	}
}

function SpawnRandomBio(num, maxTries)
{
	local i = 0
	local num_tries = 0
	while(i < num && num_tries < maxTries)
	{
		local node_id = RandomInt( 0, InfoNodes.GetNumNodes() - 1 );
		local node_type = InfoNodes.GetNodeType( node_id );
		
		if ( node_type != NODE_GROUND )
			continue;
			
		num_tries++;
		
		if ( ValidSpawnPointRng( node_id, InfoNodes.GetNodePosition( node_id, HULL_TINY ) ) )
		{
			local extraItem = Entities.CreateByClassname( "asw_alien_goo" );
			extraItem.SetModel("models/aliens/biomass/biomassl.mdl")
			extraItem.SetAngles(35, RandomFloat(1, 359), 0)
			extraItem.SetOrigin( InfoNodes.GetNodePosition( node_id, HULL_TINY ) - Vector(0, 0, 35) );			
			extraItem.Spawn();
			
			i++;
		}
	}
}
