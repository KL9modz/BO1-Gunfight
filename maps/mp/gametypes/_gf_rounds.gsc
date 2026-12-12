


#include maps\mp\gametypes\_gf_hud;
#include maps\mp\gametypes\_hud_util;







gf_isHuman( p )
{
    return ( !( p istestclient() ) && !( p isdemoclient() ) );
}

gf_isRealBot( p )
{
    return ( p istestclient() && !( p isdemoclient() ) );
}


gf_holdsSeat( p )
{
    return ( !( p isdemoclient() ) );
}



gf_countdownTickAlias()
{
    return "mpl_ui_timer_countdown";
}



gf_finalTickWindowMs()
{
    return 10000;
}

gf_registerOvertimeLimitDvar()
{
    level.gf_overtimeLimitDvar = "scr_" + level.gameType + "_overtimelimit";
    gf_getOvertimeLimit();
}

gf_getOvertimeLimit()
{
    if ( !isDefined( level.gf_overtimeLimitDvar ) )
        level.gf_overtimeLimitDvar = "scr_" + level.gameType + "_overtimelimit";

    
    
    if ( isDefined( level.gf_largeMode ) && level.gf_largeMode )
        value = gf_cfgFloat( level.gf_overtimeLimitDvar + "_large", 30, 0, 120 );
    else
        value = gf_cfgFloat( level.gf_overtimeLimitDvar, 15, 0, 120 );

    level.gf_cfg_overtimeLimit = value;
    return value;
}



gf_getCaptureTime()
{
    if ( isDefined( level.gf_largeMode ) && level.gf_largeMode )
        return gf_cfgFloat( "gf_capture_time_large", 5, 0.5, 60 );
    return gf_cfgFloat( "gf_capture_time", 3.5, 0.5, 60 );
}



















gf_menuPublishInfo()
{
    roundLen = 0;
    if ( isDefined( level.timeLimit ) && level.timeLimit > 0 )
        roundLen = level.timeLimit;   

    info = [];
    info["score"] = getDvar( "scr_" + level.gameType + "_scorelimit" );
    info["swap"]  = getDvar( "scr_" + level.gameType + "_roundswitch" );
    info["rot"]   = getDvar( "scr_" + level.gameType + "_roundsperloadout" );
    info["round"] = "" + gf_menuRoundShown( roundLen * 60 );
    info["ot"]    = gf_menuNumStr( gf_getOvertimeLimit() );
    info["cap"]   = gf_menuNumStr( gf_getCaptureTime() );
    if ( isDefined( level.gf_largeMode ) && level.gf_largeMode )
        info["mode"] = "LARGE";
    else
        info["mode"] = "SMALL";
    info["next"]  = gf_menuNextMap();
    info["bots"]  = gf_menuBotsText();

    level.gf_menuInfo    = info;
    level.gf_menuInfoSig = info["score"] + "|" + info["swap"] + "|" + info["rot"] + "|" + info["round"] + "|"
                         + info["ot"] + "|" + info["cap"] + "|" + info["mode"] + "|" + info["next"] + "|"
                         + info["bots"];
}




gf_menuRoundShown( secs )
{
    shown = int( secs / 5 + 0.5 ) * 5;
    if ( secs > 0 && shown < 5 )
        shown = 5;
    return shown;
}





gf_menuBotsText()
{
    text = "None";
    return text;
}







gf_menuNextMap()
{
    
    
    if ( isDefined( game["gf_queuedMap"] ) )
        return game["gf_queuedMap"];
    m = gf_menuFirstMapToken( getDvar( "sv_maprotationcurrent" ) );
    if ( !isDefined( m ) )
        m = gf_menuFirstMapToken( getDvar( "sv_maprotation" ) );
    if ( !isDefined( m ) )
        return "";
    return m;
}

gf_menuFirstMapToken( rot )
{
    if ( !isDefined( rot ) || rot == "" )
        return undefined;
    tok = strTok( rot, " " );
    for ( i = 0; i + 1 < tok.size; i++ )
    {
        if ( toLower( tok[i] ) == "map" )
            return tok[i + 1];
    }
    return undefined;
}



gf_menuNumStr( v )
{
    if ( v == int( v ) )
        return "" + int( v );
    return "" + v;
}



gf_cfgFloat( dvar, def, lo, hi )
{
    if ( GetDvar( dvar ) == "" )
        setDvar( dvar, def );

    v = GetDvarFloat( dvar );
    clamped = maps\mp\gametypes\_globallogic_utils::getValueInRange( v, lo, hi );
    if ( clamped != v )
        setDvar( dvar, clamped );   
    return clamped;
}









gf_cfgInt( dvar, def, lo, hi )
{
    if ( GetDvar( dvar ) == "" )
        setDvar( dvar, def );

    v = GetDvarInt( dvar );
    clamped = v;
    if ( clamped < lo ) clamped = lo;
    if ( clamped > hi ) clamped = hi;
    if ( clamped != v )
        setDvar( dvar, clamped );   
    return clamped;
}



















gf_stampTeamWriter( who, team )
{
    self.pers["gf_teamWriter"]     = who;
    self.pers["gf_teamWriterTo"]   = team;
    
    
    
    if ( isDefined( level.gf_roundGen ) )
        self.pers["gf_teamWriterGen"] = level.gf_roundGen;
    else
        self.pers["gf_teamWriterGen"] = 0;
}








gf_setTeamFields( who, team )
{
    self gf_stampTeamWriter( who, team );
    
    
    
    
    
    
    
    
    if ( team != "spectator" )
        self.pers["gf_specReason"] = undefined;
    self.pers["team"]  = team;
    self.team          = team;
    self.sessionteam   = team;
    if ( gf_isHuman( self ) )
        self gf_pushEscMenu( team );
}






























gf_pushEscMenu( team )
{
    key = "menu_team";                                 
    if ( team == "allies" || team == "axis" )
        key = "menu_class_" + team;
    
    
    if ( !isDefined( game[ key ] ) || game[ key ] == "" )
        return;
    self setClientDvar( "g_scriptMainMenu", game[ key ] );
}
































gf_stockViewKick()
{
    return 0.2;
}




gf_flinchScale()
{
    return gf_cfgFloat( "scr_gf_flinch", 0.5, 0, 3 );
}













gf_headshotScale()
{
    return gf_cfgFloat( "scr_gf_headshot_scale", 0.8, 0, 3 );
}

gf_applyFlinch()
{
    scale = gf_flinchScale();
    setDvar( "bg_viewKickScale", gf_stockViewKick() * scale );

    
    
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[i];
        if ( !gf_isHuman( p ) )
            continue;                                  
        p setClientDvar( "bg_viewKickScale", gf_stockViewKick() * scale );
    }
    return scale;
}















gf_applyFlinchClient()
{
    scale = gf_flinchScale();
    self setClientDvar( "bg_viewKickScale", gf_stockViewKick() * scale );
}



















gf_applyJumpFatigue()
{
    on = int( gf_cfgFloat( "scr_gf_jump_fatigue", 0, 0, 1 ) );  
    setDvar( "jump_slowdownEnable", on );
    return on;
}














gf_applyAllowVote()
{
    on = int( gf_cfgFloat( "scr_gf_allowvote", 0, 0, 1 ) );
    setDvar( "g_allowvote", on );
    return on;
}

















gf_applySprintUnlimited()
{
    on = int( gf_cfgFloat( "scr_gf_sprint_unlimited", 0, 0, 1 ) );  
    setDvar( "player_sprintUnlimited", on );

    
    
    
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[i];
        if ( !gf_isHuman( p ) )
            continue;                                   
        p setClientDvar( "player_sprintUnlimited", on );
    }
    return on;
}







gf_applySprintUnlimitedClient()
{
    self setClientDvar( "player_sprintUnlimited", int( gf_cfgFloat( "scr_gf_sprint_unlimited", 0, 0, 1 ) ) );
}














































































gf_killcamFloor()
{
    return gf_cfgFloat( "scr_gf_killcam_slowmo", 0.6, 0.25, 1 );   
}





gf_killcamCamTime()
{
    if ( getDvar( "scr_killcam_time" ) != "" )
        return getDvarFloat( "scr_killcam_time" );

    return 5.0;
}


















gf_killcamSlowmoClamp( myGen )
{
    floor = gf_killcamFloor();
    if ( floor <= 0.25 )
        return;                     

    
    
    
    
    
    level waittill( "play_final_killcam" );

    if ( gf_roundGenChanged( myGen ) )
        return;

    
    
    
    if ( !isDefined( level.inFinalKillcam ) || !level.inFinalKillcam )
        return;

    t0      = gettime();
    camtime = gf_killcamCamTime();

    
    
    
    
    deathTime = t0 + 50 + int( camtime * 1000 );

    
    
    
    delay = camtime - 2.1;
    if ( delay > 0 )
        wait( delay );

    while ( gettime() < deathTime + 900 )        
    {
        if ( gf_roundGenChanged( myGen ) )
            return;

        SetTimeScale( floor, int( deathTime - 500 ) );
        wait 0.1;
    }

    SetTimeScale( 1.0, gettime() + 500 );
}








gf_resetTimeScale()
{
    SetTimeScale( 1.0, gettime() );
}




gf_nativePrematchTicker()
{
    level endon( "game_ended" );

    tickObj = spawn( "script_origin", ( 0, 0, 0 ) );
    while ( isDefined( level.inPrematchPeriod ) && level.inPrematchPeriod )
    {
        tickObj playSound( gf_countdownTickAlias() );
        wait 1.0;
    }
    tickObj delete();
}










gf_anyTrackedClientLoading()
{
    if ( !isDefined( level.gf_loadGateSeen ) )
        return false;
    for ( i = 0; i < level.gf_loadGateSeen.size; i++ )
    {
        p = level.gf_loadGateSeen[i];
        if ( !isDefined( p ) )
            continue;
        if ( !gf_isHuman( p ) )   
            continue;
        if ( isDefined( p.statusicon ) && p.statusicon == "hud_status_connecting" )
            return true;
    }
    return false;
}




























gf_resolveTeamMode()
{
    dvar = "scr_" + level.gameType + "_teamspawnmode";
    mode = GetDvar( dvar );
    if ( mode != "auto" && mode != "large" && mode != "small" )
    {
        mode = "auto";
        setDvar( dvar, mode );
    }

    if ( mode == "large" )
    {
        level.gf_largeMode = true;
        return;
    }
    if ( mode == "small" )
    {
        level.gf_largeMode = false;
        return;
    }

    if ( isDefined( game["gf_autoLargeMode"] ) )
    {
        level.gf_largeMode = game["gf_autoLargeMode"];
        return;
    }

    
    
    level.gf_largeMode = gf_autoLargeFromHumans( gf_countSeatedHumans() );
}




gf_updateAutoTeamMode()
{
    if ( GetDvar( "scr_" + level.gameType + "_teamspawnmode" ) != "auto" )
        return;

    game["gf_autoLargeMode"] = gf_autoLargeFromHumans( gf_countSeatedHumans() );
}



gf_countSeatedHumans()
{
    count = 0;
    players = level.players;
    for ( i = 0; i < players.size; i++ )
    {
        p = players[i];
        if ( !isDefined( p ) || !gf_isHuman( p ) )
            continue;
        if ( !isDefined( p.pers["team"] ) )
            continue;
        if ( p.pers["team"] == "allies" || p.pers["team"] == "axis" )
            count++;
    }
    return count;
}











gf_autoLargeFromHumans( seatedHumans )
{
    return ( seatedHumans >= 9 );
}



gf_playerSpawnedCB()
{
    level notify( "spawned_player" );

    
    
    
    
    
    if ( gf_isHuman( self )
        && ( !isDefined( level.gf_inLobbyHold ) || !level.gf_inLobbyHold ) )
        self setClientDvar( "ui_gf_lobby_show", "0" );

    
    
    
    
    
    
    
    
    self.enableText = false;

    
    
    
    
    
    

    
    
    
    if ( gf_isHuman( self ) )
        self thread gf_parkStockScorePopup();


    
    
    
    
    
    
    
    if ( gf_isHuman( self )
        && !isDefined( self.pers["gf_welcomed"] )
        && ( !isDefined( level.gf_inLobbyHold ) || !level.gf_inLobbyHold ) )
    {
        self.pers["gf_welcomed"] = true;
        self thread gf_welcomeMessage();
    }

    
    
    maxTeam = getDvarInt( "scr_team_maxsize" );
    if ( maxTeam > 0 )
    {
        team = self.pers["team"];
        if ( team == "allies" || team == "axis" )
        {
            count = 0;
            players = level.players;
            for ( i = 0; i < players.size; i++ )
            {
                if ( players[i] == self ) continue;
                if ( players[i].pers["team"] == team ) count++;
            }
            if ( count >= maxTeam )
            {
                
                
                
                
                
                self.pers["gf_specReason"] = "maxsize";   
                self gf_setTeamFields( "maxsize", "spectator" );
                self [[level.spawnSpectator]]( self.origin, self.angles );
                return;
            }
        }
    }

    self gf_syncCaptureScore();
    self gf_initDamageScore();

    
    
    
    
    
    
    
    
    if ( !isDefined( self.pers["gf_spawnedRound"] ) || self.pers["gf_spawnedRound"] != game["roundsplayed"] )
        self gf_statNoteSpawn();

    self.pers["gf_spawnedRound"] = game["roundsplayed"];

    
    
    
    
    
    
    
    
    
    
    
    
    
    if ( !isDefined( level.gf_lobbyRestartHold ) || !level.gf_lobbyRestartHold )
    {
        if ( !isDefined( level.gf_healthHudStartRound ) || level.gf_healthHudStartRound != game["roundsplayed"] )
        {
            level.gf_healthHudStartRound = game["roundsplayed"];
            level thread gf_startHealthHUD();
        }
        gf_queueHealthHUDUpdate();
    }
    
    
    
    
    
    
    
    
    
    if ( gf_isHuman( self ) )
    {
        self gf_applyFlinchClient();
        self gf_applySprintUnlimitedClient();

        
        
        
        
        
        self gf_armRoundUnderscore();
    }
    self thread gf_onSpawned();

    
    
    
    
    
    
    
    
    if ( gf_isHuman( self )
        && ( !isDefined( level.gf_lobbyRestartHold ) || !level.gf_lobbyRestartHold ) )
        self thread gf_runHealthHUD();

}
























gf_initRoundVision()
{
    level.gf_defaultVision = getDvar( "mapname" );   
    level thread gf_applyRoundVision();
}

gf_applyRoundVision()
{
    level endon( "game_ended" );

    level waittill( "prematch_over" );

    visionSetNaked( gf_visionSetForKey( gf_roundVisionKey() ), 2.5 );
}



































gf_initRoundMusic()
{
    
    
    
    
    level.nextMusicState = "UNDERSCORE";
}












gf_spawnCueFloor()
{
    if ( isDefined( self.pers["music"] ) && isDefined( self.pers["music"].spawn ) && self.pers["music"].spawn )
        return 0;

    if ( isDefined( level.inPrematchPeriod ) && level.inPrematchPeriod )
    {
        
        
        
        
        
        return 20;
    }

    return 15;   
}




gf_armRoundUnderscore()
{
    if ( isDefined( self.gf_underscoreGen ) && self.gf_underscoreGen == level.gf_roundGen )
        return;

    cueFloor = self gf_spawnCueFloor();
    self.gf_underscoreGen = level.gf_roundGen;
    self thread gf_playerUnderscore( cueFloor );
}

gf_playerUnderscore( cueFloor )
{
    self endon( "disconnect" );

    
    
    
    
    level endon( "game_ended" );

    myGen = level.gf_roundGen;

    
    
    if ( cueFloor > 0 )
        wait( cueFloor );

    
    
    
    
    
    if ( isDefined( level.inPrematchPeriod ) && level.inPrematchPeriod )
        level waittill( "prematch_over" );

    
    
    if ( gf_roundGenChanged( myGen ) )
        return;

    
    
    
    
    
    
    
    if ( !isDefined( self.pers["music"] ) )
        return;

    self.pers["music"].currentState = "UNDERSCORE";
    self thread maps\mp\gametypes\_globallogic_audio::set_music_on_player( "UNDERSCORE", true );
}






gf_roundVisionKey()
{
    return "enhance";   
}

gf_visionSetForKey( vkey )
{
    if ( vkey == "enhance"  ) return "default_night";    
    if ( vkey == "bw"       ) return "cheat_bw";         
    if ( vkey == "berserk"  ) return "berserker";        
    if ( vkey == "thermal"  ) return "infrared";         
    if ( vkey == "hotsnow"  ) return "infrared_snow";    
    if ( vkey == "nuke"     ) return "mp_nuked";         
    if ( vkey == "film"     ) return "flashpoint";       
    if ( vkey == "bleak"    ) return "wmd";              

    
    if ( vkey == "contrast" ) return "default_night";
    if ( vkey == "invert"   ) return "default_night";
    if ( vkey == "night"    ) return "infrared";

    return level.gf_defaultVision;             
}


gf_onSpawnSpectator( origin, angles )
{
    maps\mp\gametypes\_globallogic_defaults::default_onSpawnSpectator( origin, angles );


    
    
    
    
    
    
    
    if ( isDefined( self.pers["team"] ) && self.pers["team"] != "spectator" )
        self.statusicon = "hud_death_suicide";

    
    
    
    
    
    if ( gf_isHuman( self ) )
        self setClientDvar( "ui_gf_lobby_show", "0" );

    gf_queueHealthHUDUpdate();

    
    
    
    if ( gf_isHuman( self ) )
        self thread gf_runHealthHUD();
}

gf_onSpawned()
{
    if ( self.pers["team"] != "allies" && self.pers["team"] != "axis" )
        return;

    self.gf_assisters = [];
    self.gf_dmgOnTarget = [];

    if ( !level.gf_roundActive )
        level thread gf_tryActivateRound();
}






gf_roundGenChanged( myGen )
{
    return ( !isDefined( level.gf_roundGen ) || level.gf_roundGen != myGen );
}

gf_tryActivateRound()
{
    if ( level.gf_activatingRound )
        return;

    level.gf_activatingRound = true;
    level endon( "game_ended" );

    
    
    
    
    
    
    
    
    
    
    
    
    myGen = level.gf_roundGen;

    
    wait 0.2;

    if ( level.gf_roundActive || gf_roundGenChanged( myGen ) )
    {
        
        
        
        
        
        if ( !gf_roundGenChanged( myGen ) )
            level.gf_activatingRound = false;
        return;
    }

    level.gf_warnedLastPlayer = [];
    gf_forceHealthHUDUpdate();

    
    
    
    
    
    
    
    if ( isDefined( level.inPrematchPeriod ) && level.inPrematchPeriod )
        level waittill( "prematch_over" );

    
    
    
    if ( level.gf_roundActive || gf_roundGenChanged( myGen ) )
    {
        if ( !gf_roundGenChanged( myGen ) )   
            level.gf_activatingRound = false;
        return;
    }

    level.gf_roundEnding = false;
    level.gf_roundActive = true;

    
    
    level thread gf_roundLogStart();

    
    
    
    
    
    level thread gf_roundWatchdog( myGen );

    
    
    
    
    
    
    
    maps\mp\gametypes\_globallogic_utils::pauseTimer();
    level.grenadeLauncherDudTime = -1;
    level.thrownGrenadeDudTime   = -1;

    
    
    
    
    
    
    
    
    
    graceFloor = gettime() + 3000;

    
    
    
    
    
    
    level thread gf_closeGraceEarly( graceFloor );

    
    
    
    
    gf_updateAutoTeamMode();

    
    
    
    gf_startRoundClock();


    level.gf_activatingRound = false;
}












gf_roundWatchdog( myGen )
{
    level endon( "game_ended" );
    level endon( "gf_round_over" );   

    activeSince = gettime();
    emptySince  = undefined;
    lastTick    = gettime();
    liveMs      = 0;                  
    hungCap     = gf_hungRoundCapMs();

    for ( ;; )
    {
        wait 1;

        
        
        if ( gf_roundGenChanged( myGen ) )
            return;
        if ( !isDefined( level.gf_roundActive ) || !level.gf_roundActive )
            return;
        if ( isDefined( level.gf_roundEnding ) && level.gf_roundEnding )
            return;

        now     = gettime();
        elapsed = now - activeSince;

        
        
        
        
        if ( elapsed > 65000 )
        {
            if ( isDefined( level.inGracePeriod ) && level.inGracePeriod && !gf_anyTrackedClientLoading() )
            {
                logPrint( "GF_WATCHDOG: grace overstayed " + elapsed + "ms — force-closing\n" );
                level.inGracePeriod = false;
                level thread maps\mp\gametypes\_globallogic::updateTeamStatus();
            }
            if ( ( !isDefined( level.gf_roundClockRunning ) || !level.gf_roundClockRunning )
                && ( !isDefined( level.gf_overtimeActive ) || !level.gf_overtimeActive ) )
            {
                logPrint( "GF_WATCHDOG: round clock never started — starting it\n" );
                gf_startRoundClock();
            }
        }

        
        
        
        
        
        
        
        
        
        
        
        
        
        
        
        if ( !( isDefined( level.gf_matchPaused ) && level.gf_matchPaused ) )
            liveMs += ( now - lastTick );
        lastTick = now;

        if ( liveMs > hungCap )
        {
            otState = "0";
            if ( isDefined( level.gf_overtimeActive ) && level.gf_overtimeActive )
            {
                otState = "1";
                if ( isDefined( level.gf_overtimePaused ) && level.gf_overtimePaused )
                    otState = "1-paused";
            }

            hpWinner = gf_getHPWinner();
            logPrint( "GF_WATCHDOG: round hung " + liveMs + "ms (cap " + hungCap + "ms, overtime "
                      + otState + ", allies=" + gf_getTeamHP( "allies" ) + "hp axis="
                      + gf_getTeamHP( "axis" ) + "hp) — forcing round end -> " + hpWinner + "\n" );
            gf_setEndReason( "health", hpWinner );
            level.gf_rdSource = "watchdog";   
            
            
            level thread gf_hungRoundForceEnd( hpWinner );
            return;
        }

        
        
        
        
        
        aliveA = 0;
        aliveX = 0;
        if ( isDefined( level.aliveCount ) )
        {
            if ( isDefined( level.aliveCount["allies"] ) ) aliveA = level.aliveCount["allies"];
            if ( isDefined( level.aliveCount["axis"] ) )   aliveX = level.aliveCount["axis"];
        }

        graceOpen = ( isDefined( level.inGracePeriod ) && level.inGracePeriod );

        if ( ( aliveA == 0 || aliveX == 0 ) && !graceOpen )
        {
            if ( !isDefined( emptySince ) )
                emptySince = now;
            else if ( now - emptySince > 3000 )
            {
                if ( aliveA == 0 && aliveX == 0 )
                    winner = "tie";
                else if ( aliveA == 0 )
                    winner = "axis";
                else
                    winner = "allies";

                logPrint( "GF_WATCHDOG: team wipe not ended (allies=" + aliveA + " axis=" + aliveX + ") — forcing round end -> " + winner + "\n" );
                gf_setEndReason( "elim", winner );
                level.gf_rdSource = "watchdog";
                
                
                
                
                level thread gf_endRound( winner );
                return;
            }
        }
        else
            emptySince = undefined;
    }
}





gf_hungRoundCapMs()
{
    roundLen = 0.7;                                   
    if ( isDefined( level.timeLimit ) && level.timeLimit > 0 )
        roundLen = level.timeLimit;

    budget = ( roundLen * 60 * 1000 ) + ( gf_getOvertimeLimit() * 1000 );
    return int( budget + 300000 );
}





gf_hungRoundForceEnd( winner )
{
    if ( isDefined( level.gf_overtimeActive ) && level.gf_overtimeActive )
    {
        
        
        
        
        
        if ( gf_overtimeResolved() )
        {
            if ( isDefined( level.gf_otWinner ) )
                winner = level.gf_otWinner;
            logPrint( "GF_WATCHDOG: overtime resolved but never ended — tearing it down -> " + winner + "\n" );
            zone = level.gf_otZone;
            level.gf_otZone = undefined;
            level.gf_roundEnding = true;
            level.gf_overtimeClockRunning = false;
            gf_cleanupOvertimeZone( zone );
            gf_cleanupOvertimeTimerState();
            gf_endRound( winner );
            return;
        }
        if ( gf_resolveOvertime( winner ) )
            return;
    }
    gf_endRound( winner );
}





























gf_postRoundWatchdog( myGen )
{
    start = gettime();

    for ( ;; )
    {
        wait 1;

        
        
        if ( gf_roundGenChanged( myGen ) )
            return;

        elapsed = gettime() - start;

        
        
        if ( elapsed < 20000 )
            continue;

        if ( gf_breakRoundEndDeadlock( elapsed ) )
            return;

        
        
        
        if ( elapsed > 180000 )
        {
            logPrint( "GF_ENDWATCH: round end still hung after " + elapsed + "ms with no orphaned flag — giving up\n" );
            return;
        }
    }
}





gf_breakRoundEndDeadlock( elapsed )
{
    cleared = 0;
    players = level.players;

    for ( i = 0; i < players.size; i++ )
    {
        p = players[i];
        if ( !isDefined( p ) )
            continue;

        who = "";
        if ( isDefined( p.name ) )
            who = p.name;
        kind = "human";
        if ( !gf_holdsSeat( p ) )
            kind = "demo";
        else if ( gf_isRealBot( p ) )
            kind = "bot";

        
        
        if ( isDefined( p.killcam ) )
        {
            p.killcam = undefined;
            p notify( "end_killcam" );   
            logPrint( "GF_ENDWATCH: orphaned .killcam on " + kind + " '" + who + "' after "
                      + elapsed + "ms — cleared (round end was deadlocked)\n" );
            cleared++;
        }

        
        if ( isDefined( p.doingNotify ) && p.doingNotify )
        {
            p.doingNotify = false;
            logPrint( "GF_ENDWATCH: orphaned .doingNotify on " + kind + " '" + who + "' after "
                      + elapsed + "ms — cleared (round end was deadlocked)\n" );
            cleared++;
        }
    }

    return cleared;
}







gf_closeGraceEarly( floorTime )
{
    level endon( "game_ended" );

    while ( gettime() < floorTime )
        wait 0.1;


    level.inGracePeriod = false;
    level thread maps\mp\gametypes\_globallogic::updateTeamStatus();
}











gf_startRoundClock()
{
    
    
    roundLen = 0.7;
    if ( isDefined( level.timeLimit ) && level.timeLimit > 0 )
        roundLen = level.timeLimit;

    level.gf_roundRemaining    = roundLen * 60 * 1000;
    level.gf_roundLastTime     = gettime();
    level.gf_roundLastTick     = undefined;
    level.gf_roundWarned       = false;
    level.gf_roundClockRunning = true;
    level.gf_roundPaused       = false;
    level.timeLimitOverride    = true;

    
    
    
    
    if ( isDefined( level.gf_matchPaused ) && level.gf_matchPaused )
        level.gf_roundPaused = true;

    if ( isDefined( level.gf_roundTickObject ) )
        level.gf_roundTickObject delete();
    level.gf_roundTickObject = spawn( "script_origin", ( 0, 0, 0 ) );

    maps\mp\gametypes\_globallogic_utils::pauseTimer();
    if ( level.gf_roundPaused )
        setGameEndTime( 0 );   
    else
        gf_updateRoundGameEndTime();

    
    
    
    
    
    
    
    
    level.grenadeLauncherDudTime = -1;
    level.thrownGrenadeDudTime   = -1;

    level thread gf_roundClock();
}

gf_roundClock()
{
    level endon( "game_ended" );
    level endon( "gf_round_over" );   

    while ( isDefined( level.gf_roundClockRunning ) && level.gf_roundClockRunning )
    {
        gf_syncRoundRemaining();

        if ( level.gf_roundRemaining <= 0 )
        {
            level.gf_roundClockRunning = false;
            
            
            
            gf_cleanupRoundTimerState();

            
            
            
            
            
            
            level thread gf_onTimeLimit();
            return;
        }

        
        
        
        if ( !isDefined( level.gf_roundPaused ) || !level.gf_roundPaused )
        {
            gf_updateRoundGameEndTime();
            gf_updateRoundWarning();
        }

        wait 0.1;
    }
}

gf_syncRoundRemaining()
{
    if ( !isDefined( level.gf_roundLastTime ) )
        level.gf_roundLastTime = gettime();

    now = gettime();
    elapsed = now - level.gf_roundLastTime;
    level.gf_roundLastTime = now;

    
    
    if ( isDefined( level.gf_roundPaused ) && level.gf_roundPaused )
        return;

    if ( elapsed > 0 )
        level.gf_roundRemaining -= elapsed;

    if ( level.gf_roundRemaining < 0 )
        level.gf_roundRemaining = 0;
}

gf_updateRoundGameEndTime()
{
    if ( !isDefined( level.gf_roundRemaining ) )
        return;

    remaining = level.gf_roundRemaining;
    if ( remaining < 0 )
        remaining = 0;

    setGameEndTime( int( gettime() + remaining ) );
}

gf_updateRoundWarning()
{
    if ( !isDefined( level.gf_roundRemaining ) )
        return;

    remaining = level.gf_roundRemaining;

    
    
    
    if ( remaining <= 15000 && ( !isDefined( level.gf_roundWarned ) || !level.gf_roundWarned ) )
    {
        level.gf_roundWarned = true;
        maps\mp\gametypes\_globallogic_audio::leaderDialog( "timesup" );
    }

    
    if ( remaining <= 0 || remaining > gf_finalTickWindowMs() )
        return;

    tick = int( ( remaining + 999 ) / 1000 );
    if ( tick < 1 || tick > 10 )
        return;

    if ( isDefined( level.gf_roundLastTick ) && level.gf_roundLastTick == tick )
        return;

    level.gf_roundLastTick = tick;

    if ( isDefined( level.gf_roundTickObject ) )
        level.gf_roundTickObject playSound( gf_countdownTickAlias() );
}

gf_cleanupRoundTimerState()
{
    level.gf_roundClockRunning = false;
    level.gf_roundRemaining    = undefined;
    level.gf_roundLastTime     = undefined;
    level.gf_roundLastTick     = undefined;

    if ( isDefined( level.gf_roundTickObject ) )
    {
        level.gf_roundTickObject delete();
        level.gf_roundTickObject = undefined;
    }
}
















gf_endRound( winner )
{
    if ( gf_resolveOvertime( winner ) )
        return;

    level.gf_roundEnding = true;
    level.gf_roundActive = false;

    
    
    gf_cleanupRoundTimerState();

    gf_forceHealthHUDUpdate();

    if ( isDefined( winner ) && winner != "tie" )
        [[level._setTeamScore]]( winner, [[level._getTeamScore]]( winner ) + 1 );

    
    
    
    gf_statFlushRound( winner, game["roundsplayed"] );

    
    
    reasonText = "";
    if ( isDefined( level.gf_endReasonText ) )
        reasonText = level.gf_endReasonText;
    level.gf_endReasonText = undefined;

    
    
    level.gf_rdViaEndRound = true;

    
    
    
    
    level thread gf_postRoundWatchdog( level.gf_roundGen );

    
    
    
    
    level thread gf_killcamSlowmoClamp( level.gf_roundGen );


    
    
    
    
    
    
    
    
    
    
    
    
    
    level notify( "gf_round_over" );

    level thread maps\mp\gametypes\_killcam::startLastKillcam();
    level thread maps\mp\gametypes\_globallogic::endGame( winner, reasonText );
}

gf_onDeadEvent( team )
{
    if ( level.gf_roundEnding ) return;
    if ( !level.gf_roundActive ) return;

    if ( team == "all" )
        winner = "tie";
    else
        winner = maps\mp\_utility::getOtherTeam( team );

    gf_forceHealthHUDUpdate();
    gf_setEndReason( "elim", winner );
    gf_endRound( winner );
}

gf_onTimeLimit()
{
    if ( level.gf_roundEnding ) return;

    if ( isDefined( level.gf_overtimeActive ) && level.gf_overtimeActive )
    {
        hpWinner = gf_getHPWinner();
        gf_setEndReason( "health", hpWinner );
        gf_resolveOvertime( hpWinner );
        return;
    }

    alliesHP = gf_getTeamHP( "allies" );
    axisHP   = gf_getTeamHP( "axis"   );

    
    if ( alliesHP > 0 && axisHP > 0 )
    {
        overtimeLimit = gf_getOvertimeLimit();
        if ( overtimeLimit <= 0 )
        {
            hpWinner = gf_getHPWinner();
            gf_setEndReason( "health", hpWinner );
            gf_endRound( hpWinner );
            return;
        }

        gf_beginOvertime( overtimeLimit );
        return;
    }

    hpWinner = gf_getHPWinner();
    gf_setEndReason( "health", hpWinner );
    gf_endRound( hpWinner );
}

gf_resolveOvertime( winner )
{
    if ( !isDefined( level.gf_overtimeActive ) || !level.gf_overtimeActive )
        return false;

    if ( isDefined( level.gf_overtimeResolving ) && level.gf_overtimeResolving )
        return true;

    
    
    
    level.gf_otWinner = winner;
    level.gf_overtimeResolving = true;
    level notify( "gf_ot_done", winner );
    return true;
}



gf_overtimeResolved()
{
    return isDefined( level.gf_overtimeResolving ) && level.gf_overtimeResolving;
}

gf_beginOvertime( overtimeLimit )
{
    level.gf_overtimeActive        = true;
    level.gf_overtimeResolving     = false;
    level.gf_otWinner              = undefined;
    level.gf_otZone                = undefined;
    level.gf_overtimePaused        = false;
    level.gf_overtimePauseDepth    = 0;
    level.gf_overtimeRemaining     = overtimeLimit * 1000;
    level.gf_overtimeLastTime      = gettime();
    level.gf_overtimeLastTickMs    = undefined;
    level.gf_overtimeClockRunning  = true;
    level.inOvertime               = true;
    level.timeLimitOverride        = true;
    level.gf_rdOtStartMs           = gettime();   

    if ( isDefined( level.gf_overtimeTickObject ) )
        level.gf_overtimeTickObject delete();
    level.gf_overtimeTickObject = spawn( "script_origin", ( 0, 0, 0 ) );

    maps\mp\gametypes\_globallogic_utils::pauseTimer();
    gf_updateOvertimeGameEndTime();

    level thread gf_overtime();
}

gf_overtime()
{
    level endon( "game_ended" );

    gf_showOvertimeMessage();

    
    
    
    
    
    zone = undefined;
    if ( !gf_overtimeResolved() )
    {
        
        if ( !isDefined( level.numGametypeReservedObjectives ) )
            level.numGametypeReservedObjectives = 0;
        if ( !isDefined( level.releasedObjectives ) )
            level.releasedObjectives = [];

        zone = gf_createOvertimeZone();
        level.gf_otZone = zone;   
    }

    if ( !gf_overtimeResolved() )
    {
        
        
        
        
        
        
        
        
        
        level thread gf_overtimeZoneGameEndCleanup( zone );


        level thread gf_overtimeClock();
    }

    
    if ( gf_overtimeResolved() )
        winner = level.gf_otWinner;
    else
        level waittill( "gf_ot_done", winner );

    
    
    if ( !isDefined( level.gf_overtimeActive ) || !level.gf_overtimeActive )
        return;

    level.gf_otZone = undefined;
    level.gf_roundEnding = true;
    level.gf_overtimeClockRunning = false;
    gf_cleanupOvertimeZone( zone );
    gf_cleanupOvertimeTimerState();

    gf_endRound( winner );
}

gf_overtimeZoneGameEndCleanup( zone )
{
    level endon( "gf_ot_done" );
    level waittill( "game_ended" );
    gf_cleanupOvertimeZone( zone );
}

gf_showOvertimeMessage()
{
    maps\mp\_utility::playSoundOnPlayers( "mpl_hq_cap_us" );

    
    
    maps\mp\gametypes\_globallogic_audio::leaderDialog( "overtime" );

    
    level thread gf_overtimeCueVO();

    titleText = &"MP_OVERTIME_CAPS";
    if ( isDefined( game["strings"] ) && isDefined( game["strings"]["overtime"] ) )
        titleText = game["strings"]["overtime"];

    
    
    overtimeMsgDuration = 5.0;

    for ( i = 0; i < level.players.size; i++ )
    {
        player = level.players[i];
        if ( !isDefined( player ) || !isPlayer( player ) )
            continue;

        player thread maps\mp\gametypes\_hud_message::oldNotifyMessage( titleText, undefined, undefined, ( 1, 0, 0 ), undefined, overtimeMsgDuration );
    }
}














gf_overtimeCueVO()
{
    level endon( "gf_ot_done" );
    level endon( "game_ended" );

    
    
    wait( 1.0 );

    if ( isDefined( level.allowAnnouncer ) && !level.allowAnnouncer )
        return;
    if ( !isDefined( game["dialog"] ) || !isDefined( game["dialog"]["gf_overtime_cue"] ) )
        return;

    for ( i = 0; i < level.players.size; i++ )
    {
        player = level.players[i];
        if ( !isDefined( player ) || !isPlayer( player ) )
            continue;

        team = player.pers["team"];
        if ( !isDefined( team ) || ( team != "allies" && team != "axis" ) )
            continue;

        if ( isDefined( level.wagerMatch ) && level.wagerMatch )
            faction = "vox_wm_";
        else if ( isDefined( game["voice"] ) && isDefined( game["voice"][team] ) )
            faction = game["voice"][team];
        else
            continue;

        player playLocalSound( faction + game["dialog"]["gf_overtime_cue"] );
    }
}

gf_overtimeClock()
{
    level endon( "game_ended" );

    while ( isDefined( level.gf_overtimeClockRunning ) && level.gf_overtimeClockRunning )
    {
        if ( !level.gf_overtimeActive || level.gf_overtimeResolving )
            return;

        gf_syncOvertimeRemaining();
        if ( level.gf_overtimeRemaining <= 0 )
        {
            hpWinner = gf_getHPWinner();
            gf_setEndReason( "health", hpWinner );
            gf_resolveOvertime( hpWinner );
            return;
        }

        if ( !isDefined( level.gf_overtimePaused ) || !level.gf_overtimePaused )
        {
            gf_updateOvertimeGameEndTime();
            gf_updateOvertimeTickSound();
        }

        wait 0.1;
    }
}

gf_syncOvertimeRemaining()
{
    if ( !isDefined( level.gf_overtimeLastTime ) )
        level.gf_overtimeLastTime = gettime();

    now = gettime();
    elapsed = now - level.gf_overtimeLastTime;
    level.gf_overtimeLastTime = now;

    if ( isDefined( level.gf_overtimePaused ) && level.gf_overtimePaused )
        return;

    if ( elapsed > 0 )
        level.gf_overtimeRemaining -= elapsed;

    if ( level.gf_overtimeRemaining < 0 )
        level.gf_overtimeRemaining = 0;
}

gf_updateOvertimeGameEndTime()
{
    if ( !isDefined( level.gf_overtimeRemaining ) )
        return;

    remaining = level.gf_overtimeRemaining;
    if ( remaining < 0 )
        remaining = 0;

    setGameEndTime( int( gettime() + remaining ) );
}

gf_updateOvertimeTickSound()
{
    if ( !isDefined( level.gf_overtimeRemaining ) )
        return;

    remaining = level.gf_overtimeRemaining;
    if ( remaining <= 0 || remaining > gf_finalTickWindowMs() )   
        return;

    
    
    
    
    if ( remaining > 5000 )  interval = 1000;   
    else                     interval = 500;    

    
    
    if ( isDefined( level.gf_overtimeLastTickMs ) && ( level.gf_overtimeLastTickMs - remaining ) < interval )
        return;

    level.gf_overtimeLastTickMs = remaining;

    if ( isDefined( level.gf_overtimeTickObject ) )
        level.gf_overtimeTickObject playSound( gf_countdownTickAlias() );
}

gf_pauseOvertimeForCapture()
{
    if ( !isDefined( level.gf_overtimeActive ) || !level.gf_overtimeActive )
        return;

    if ( !isDefined( level.gf_overtimePauseDepth ) )
        level.gf_overtimePauseDepth = 0;

    level.gf_overtimePauseDepth++;
    if ( level.gf_overtimePauseDepth > 1 )
        return;

    gf_syncOvertimeRemaining();
    level.gf_overtimePaused = true;
    setGameEndTime( 0 );   
}

gf_resumeOvertimeForCapture()
{
    if ( !isDefined( level.gf_overtimeActive ) || !level.gf_overtimeActive )
        return;

    if ( !isDefined( level.gf_overtimePauseDepth ) || level.gf_overtimePauseDepth <= 0 )
        level.gf_overtimePauseDepth = 0;
    else
        level.gf_overtimePauseDepth--;

    if ( level.gf_overtimePauseDepth > 0 )
        return;

    level.gf_overtimePaused = false;
    level.gf_overtimeLastTime = gettime();
    gf_updateOvertimeGameEndTime();
}

gf_cleanupOvertimeTimerState()
{
    level.gf_overtimeActive       = false;
    level.gf_overtimeResolving    = false;
    level.gf_overtimePaused       = false;
    level.gf_overtimePauseDepth   = 0;
    level.gf_overtimeRemaining    = undefined;
    level.gf_overtimeLastTime     = undefined;
    level.gf_overtimeLastTickMs   = undefined;
    level.gf_overtimeClockRunning = false;
    level.inOvertime              = false;
    level.timeLimitOverride       = false;

    if ( isDefined( level.gf_overtimeTickObject ) )
    {
        level.gf_overtimeTickObject delete();
        level.gf_overtimeTickObject = undefined;
    }

    setGameEndTime( 0 );
}












gf_setOvertimeZoneIcons( zone, friendlyIcon, enemyIcon )
{
    zone maps\mp\gametypes\_gameobjects::set2DIcon( "friendly", "compass_waypoint_" + friendlyIcon );
    zone maps\mp\gametypes\_gameobjects::set3DIcon( "friendly", "waypoint_"         + friendlyIcon );
    zone maps\mp\gametypes\_gameobjects::set2DIcon( "enemy",    "compass_waypoint_" + enemyIcon );
    zone maps\mp\gametypes\_gameobjects::set3DIcon( "enemy",    "waypoint_"         + enemyIcon );
}

gf_setOvertimeZoneIconColor( zone, team )
{
    if ( !isDefined( zone ) )
        return;

    if ( isDefined( zone.flagModel ) )
    {
        if ( team == "allies" )
            zone.flagModel setModel( "mp_flag_allies_1" );
        else if ( team == "axis" )
            zone.flagModel setModel( "mp_flag_axis_1" );
        else
            zone.flagModel setModel( "mp_flag_neutral" );
    }

    
    
    
    
    if ( isDefined( zone.baseFxPos ) )
    {
        if ( isDefined( zone.baseFxHandle ) )
        {
            zone.baseFxHandle delete();
            zone.baseFxHandle = undefined;
        }

        fxAsset = level.gf_ot_baseFx_neutral;   
        if ( team == "allies" )
            fxAsset = level.gf_ot_baseFx_allies;
        else if ( team == "axis" )
            fxAsset = level.gf_ot_baseFx_axis;
        else if ( team == "contested" )
            fxAsset = level.gf_ot_baseFx_contested;

        if ( isDefined( fxAsset ) )
        {
            zone.baseFxHandle = spawnFx( fxAsset, zone.baseFxPos, zone.baseFxFwd, zone.baseFxRight );
            triggerFx( zone.baseFxHandle );
        }
    }

    
    
    
    
    if ( team == "allies" || team == "axis" )
    {
        zone maps\mp\gametypes\_gameobjects::setOwnerTeam( team );
        gf_setOvertimeZoneIcons( zone, "defend", "capture" );   
    }
    else
    {
        
        zone maps\mp\gametypes\_gameobjects::setOwnerTeam( "neutral" );
        gf_setOvertimeZoneIcons( zone, "captureneutral", "captureneutral" );
    }
}





gf_overtimeZoneVisuals( zone, flagTrigger )
{
    level endon( "game_ended" );
    level endon( "gf_ot_done" );

    curState  = "neutral";
    label     = zone maps\mp\gametypes\_gameobjects::getLabel();

    while ( true )
    {
        wait 0.1;

        if ( !isDefined( zone ) || !isDefined( flagTrigger ) )
            return;

        alliesCount = 0;
        axisCount   = 0;

        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[i];
            if ( p.sessionstate != "playing" ) continue;
            if ( !isAlive( p ) ) continue;
            if ( !( p isTouching( flagTrigger ) ) ) continue;

            team = p.pers["team"];
            if ( team == "allies" )      alliesCount++;
            else if ( team == "axis" )   axisCount++;
        }

        newState = "neutral";
        if ( alliesCount > 0 && axisCount > 0 )   newState = "contested";
        else if ( alliesCount > 0 )                newState = "allies";
        else if ( axisCount   > 0 )                newState = "axis";

        if ( newState == curState )
            continue;

        oldState = curState;
        curState  = newState;

        gf_setOvertimeZoneIconColor( zone, curState );
        setDvar( "scr_obj" + label + "_flash", int( curState != "neutral" ) );
        setDvar( "scr_obj" + label, curState );

        if ( isDefined( zone.objPoints ) )
        {
            if ( curState != "neutral" && curState != "contested" && isDefined( zone.objPoints[curState] ) )
                zone.objPoints[curState] thread maps\mp\gametypes\_objpoints::startFlashing();
            if ( oldState != "neutral" && oldState != "contested" && isDefined( zone.objPoints[oldState] ) )
                zone.objPoints[oldState] thread maps\mp\gametypes\_objpoints::stopFlashing();
        }

        if ( oldState == "neutral" && curState != "neutral" )
        {
            gf_pauseOvertimeForCapture();
        }
        else if ( oldState != "neutral" && curState == "neutral" )
        {
            if ( !isDefined( level.gf_overtimeResolving ) || !level.gf_overtimeResolving )
                gf_resumeOvertimeForCapture();
        }
    }
}

gf_cleanupOvertimeZone( zone )
{
    if ( !isDefined( zone ) )
        return;

    if ( isDefined( zone.baseFxHandle ) )
        zone.baseFxHandle delete();
    zone.baseFxHandle = undefined;
    zone.baseFxPos    = undefined;

    zone.interactTeam = "none";
    zone.onUse        = undefined;
    zone.curProgress  = 0;
    zone.claimTeam    = "none";
    zone.claimPlayer  = undefined;

    
    zone maps\mp\gametypes\_gameobjects::setOwnerTeam( "neutral" );
    zone maps\mp\gametypes\_gameobjects::setVisibleTeam( "none" );

    
    if ( isDefined( zone.objIDAllies ) )
        objective_delete( zone.objIDAllies );
    if ( isDefined( zone.objIDAxis ) )
        objective_delete( zone.objIDAxis );

    
    
    if ( isDefined( zone.objPoints ) )
    {
        if ( isDefined( zone.objPoints["allies"] ) )
            maps\mp\gametypes\_objpoints::deleteObjPoint( zone.objPoints["allies"] );
        if ( isDefined( zone.objPoints["axis"] ) )
            maps\mp\gametypes\_objpoints::deleteObjPoint( zone.objPoints["axis"] );
        zone.objPoints = [];
    }

    if ( isDefined( zone.spawnedModel ) )
        zone.spawnedModel delete();

    if ( isDefined( zone.customTrigger ) )
        zone.customTrigger delete();
}







gf_loadOvertimeApronFx()
{
    
    
    
    
    
    
    
    
    whiteFx = loadfx( "misc/fx_ui_flagbase_gf_white" );            
    goldFx  = loadfx( "env/light/fx_ray_grnd_loc_marker_ylw_mp" ); 
    redFx   = loadfx( "env/light/fx_ray_grnd_loc_marker_red_mp" ); 

    level.gf_ot_baseFx_neutral   = whiteFx;   
    level.gf_ot_baseFx_allies    = goldFx;    
    level.gf_ot_baseFx_axis      = goldFx;    
    level.gf_ot_baseFx_contested = redFx;     
}

gf_createOvertimeZone()
{
    flagTrigger = gf_getOvertimeFlagTrigger();
    if ( !isDefined( flagTrigger ) )
        return undefined;

    
    gf_loadOvertimeApronFx();

    traceStart = flagTrigger.origin + ( 0, 0, 32 );
    traceEnd   = flagTrigger.origin + ( 0, 0, -256 );
    trace      = bulletTrace( traceStart, traceEnd, false, undefined );
    upAngles   = vectorToAngles( trace["normal"] );
    fxFwd      = anglesToForward( upAngles );
    fxRight    = anglesToRight( upAngles );
    fxPos      = trace["position"] + ( 0, 0, 1 );

    
    if ( isDefined( flagTrigger.target ) )
    {
        flagModel        = getEnt( flagTrigger.target, "targetname" );
        spawnedModel     = undefined;
    }
    else
    {
        flagModel        = spawn( "script_model", flagTrigger.origin );
        flagModel.angles = flagTrigger.angles;
        spawnedModel     = flagModel;
    }
    flagModel setModel( "mp_flag_neutral" );

    visuals    = [];
    visuals[0] = flagModel;

    zone = maps\mp\gametypes\_gameobjects::createUseObject( "neutral", flagTrigger, visuals, ( 0, 0, 100 ) );

    zone maps\mp\gametypes\_gameobjects::allowUse( "any" );
    zone maps\mp\gametypes\_gameobjects::setUseTime( gf_getCaptureTime() );
    zone maps\mp\gametypes\_gameobjects::setUseText( &"MP_CAPTURING_FLAG" );
    gf_setOvertimeZoneIcons( zone, "captureneutral", "captureneutral" );
    zone maps\mp\gametypes\_gameobjects::setVisibleTeam( "any" );
    zone.onUse           = ::gf_onZoneCapture;
    zone.spawnedModel    = spawnedModel;
    zone.didStatusNotify = false;

    if ( isDefined( flagTrigger.gf_customOvertimeTrigger ) && flagTrigger.gf_customOvertimeTrigger )
        zone.customTrigger = flagTrigger;

    zone.flagModel   = flagModel;
    zone.gf_flagTrigger = flagTrigger;   
    zone.baseFxPos   = fxPos;
    zone.baseFxFwd   = fxFwd;
    zone.baseFxRight = fxRight;
    gf_setOvertimeZoneIconColor( zone, "neutral" );

    level thread gf_overtimeZoneVisuals( zone, flagTrigger );

    return zone;
}

gf_getOvertimeFlagTrigger()
{
    flag = gf_findDominationBFlag();

    
    
    
    if ( !level.gf_largeMode && isDefined( level.gf_customOvertimeLocation ) )
    {
        if ( isDefined( flag ) )
        {
            gf_applyCustomOvertimeLocationToFlag( flag, level.gf_customOvertimeLocation );
            return flag;
        }

        return gf_spawnCustomOvertimeTrigger( level.gf_customOvertimeLocation );
    }

    return flag;
}

gf_findDominationBFlag()
{
    flags = getEntArray( "flag_primary", "targetname" );
    flag = undefined;
    for ( i = 0; i < flags.size; i++ )
    {
        if ( isDefined( flags[i].script_label ) && flags[i].script_label == "_b" )
        {
            flag = flags[i];
            break;
        }
    }

    if ( !isDefined( flag ) && flags.size > 0 )
        flag = flags[ int( flags.size / 2 ) ];

    return flag;
}

gf_applyCustomOvertimeLocationToFlag( flag, location )
{
    flag.origin = location["origin"];
    flag.angles = location["angles"];

    if ( !isDefined( flag.target ) )
        return;

    visuals = getEntArray( flag.target, "targetname" );
    for ( i = 0; i < visuals.size; i++ )
    {
        visuals[i].origin = location["origin"];
        visuals[i].angles = location["angles"];
    }
}

gf_spawnCustomOvertimeTrigger( location )
{
    radius = 96;
    height = 96;

    if ( isDefined( location["radius"] ) )
        radius = location["radius"];
    if ( isDefined( location["height"] ) )
        height = location["height"];

    trigger = spawn( "trigger_radius", location["origin"], 0, radius, height );
    trigger.angles = location["angles"];
    trigger.gf_customOvertimeTrigger = true;

    return trigger;
}

gf_onZoneCapture( player )
{
    if ( !isDefined( player ) || !isPlayer( player ) ) return;
    if ( isDefined( level.gf_overtimeResolving ) && level.gf_overtimeResolving ) return;

    player gf_awardOvertimeCapture();
    gf_setEndReason( "capture", player.pers["team"] );
    gf_resolveOvertime( player.pers["team"] );
}









gf_onRoundEndGame()
{

    result = "tie";
    if ( game["roundswon"]["axis"] > game["roundswon"]["allies"] )
        result = "axis";
    else if ( game["roundswon"]["allies"] > game["roundswon"]["axis"] )
        result = "allies";

    
    
    
    
    
    
    gf_statFlushRound( undefined, game["roundsplayed"] - 1 );
    gf_statEmitMatch( result );
    
    level thread gf_roundLogMatchEnd( result );

    return result;
}



gf_onPlayerKilled( eInflictor, attacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc, psOffsetTime, deathAnimDuration )
{
    
    
    
    
    
    
    self.statusicon = "hud_death_suicide";

    
    
    self gf_statNoteKill( attacker, sMeansOfDeath );

    
    self thread gf_roundLogKill( attacker, sWeapon, sMeansOfDeath, sHitLoc );

    
    
    victimKey = "v" + int( self.entnum );

    
    
    cap = 100;
    if ( isDefined( self.maxhealth ) && self.maxhealth > 0 )
        cap = self.maxhealth;

    if ( isDefined( self.gf_assisters ) )
    {
        
        
        for ( i = 0; i < self.gf_assisters.size; i++ )
        {
            damager = self.gf_assisters[i];
            if ( !isDefined( damager ) || !isPlayer( damager ) ) continue;
            if ( !isDefined( damager.gf_dmgOnTarget ) || !isDefined( damager.gf_dmgOnTarget[victimKey] ) ) continue;

            popup = damager.gf_dmgOnTarget[victimKey];
            damager.gf_dmgOnTarget[victimKey] = undefined;
            if ( popup > cap )
                popup = cap;

            
            
            
            
            
            
            
            
            if ( getDvarInt( "gf_debug_popup" ) == 1 )
                logPrint( "GF_POPUP: " + self.name + " died, " + damager.name + " share " + popup + "\n" );

            
            
            
            
            
            if ( gf_isHuman( damager ) )
            {
                if ( isDefined( attacker ) && damager == attacker )
                    damager thread gf_showScorePopup( 2, 2 );   
                else
                    damager thread gf_showScorePopup( 1, 1 );   
            }
        }

        for ( i = 0; i < self.gf_assisters.size; i++ )
        {
            damager = self.gf_assisters[i];
            if ( !isDefined( damager ) || !isPlayer( damager ) ) continue;

            damager gf_syncDamageScore();

            
            
            
            
            
            
            
            
            if ( !isDefined( attacker ) || damager != attacker )
            {
                damager thread maps\mp\gametypes\_rank::giveRankXP( "assist" );
                
                
                
                
                
                
                if ( gf_statCountsPair( damager, self ) )
                    damager gf_statBump( "gf_stA", 1 );
            }
        }
        self.gf_assisters = [];
    }

    gf_forceHealthHUDUpdate();

    if ( isDefined( level.gf_roundActive ) && level.gf_roundActive )
    {
        victimTeam = self.pers["team"];
        if ( victimTeam == "allies" || victimTeam == "axis" )
        {
            otherTeam = maps\mp\_utility::getOtherTeam( victimTeam );
            maps\mp\_utility::playSoundOnPlayers( "mpl_flagdrop_sting_friend", victimTeam );
            maps\mp\_utility::playSoundOnPlayers( "mpl_flagget_sting_friend",  otherTeam );
        }
    }
}

gf_onPlayerDisconnect()
{
    gf_queueHealthHUDUpdate();
}

gf_onPlayerDamage( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, psOffsetTime )
{
    
    
    
    
    
    
    
    
    
    
    if ( sMeansOfDeath == "MOD_HEAD_SHOT" )
    {
        scale = gf_headshotScale();
        if ( scale != 1 )
        {
            iDamage = int( iDamage * scale );
            if ( iDamage < 1 && scale > 0 )
                iDamage = 1;   
        }
    }


    if ( iDamage <= 0 )
        return iDamage;

    if ( self.sessionstate == "playing" && isDefined( self.health ) && self.health > 0 )
        gf_queueHealthHUDUpdate();

    if ( !isDefined( eAttacker ) || !isPlayer( eAttacker ) || eAttacker == self )
        return iDamage;

    if ( !isDefined( self.pers["team"] ) || !isDefined( eAttacker.pers["team"] ) )
        return iDamage;

    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    if ( self.pers["team"] != eAttacker.pers["team"] && isDefined( self.health ) && iDamage >= self.health )
    {
        eAttacker.gf_markerColor = ( 1, 0.15, 0.15 );
        eAttacker.gf_markerFrame = gettime();
    }

    if ( self.pers["team"] == eAttacker.pers["team"] )
        return iDamage;

    if ( self.sessionstate != "playing" || eAttacker.sessionstate != "playing" )
        return iDamage;

    hp = self.health;
    if ( hp <= 0 )
        return iDamage;

    if ( isDefined( level.gf_headshotsOnly ) && level.gf_headshotsOnly )
    {
        if ( sHitLoc != "head" && sHitLoc != "helmet" )
            return 0;
    }

    damage = iDamage;
    if ( damage > hp )
        damage = hp;

    if ( damage > 0 )
    {
        
        
        if ( !isDefined( level.gf_rdFirstDmgMs ) && isDefined( level.gf_roundActive ) && level.gf_roundActive )
            level.gf_rdFirstDmgMs = gettime();

        if ( !isDefined( eAttacker.pers["gf_damage"] ) )
            eAttacker.pers["gf_damage"] = 0;

        eAttacker.pers["gf_damage"] += damage;
        gf_setPlayerScoreSilent( eAttacker, eAttacker.pers["gf_damage"] );

        
        
        
        
        
        if ( gf_statCountsPair( eAttacker, self ) )
            eAttacker gf_statBump( "gf_stDmg", damage );

        
        victimKey = "v" + int( self.entnum );
        if ( !isDefined( eAttacker.gf_dmgOnTarget ) )
            eAttacker.gf_dmgOnTarget = [];
        if ( !isDefined( eAttacker.gf_dmgOnTarget[victimKey] ) )
            eAttacker.gf_dmgOnTarget[victimKey] = 0;
        eAttacker.gf_dmgOnTarget[victimKey] += damage;

        
        if ( !isDefined( self.gf_assisters ) )
            self.gf_assisters = [];
        alreadyTracked = false;
        for ( i = 0; i < self.gf_assisters.size; i++ )
        {
            if ( self.gf_assisters[i] == eAttacker ) { alreadyTracked = true; break; }
        }
        if ( !alreadyTracked )
            self.gf_assisters[self.gf_assisters.size] = eAttacker;

        gf_queueHealthHUDUpdate();
    }

    return iDamage;
}

gf_initDamageScoring()
{
    if ( !isDefined( game["gf_damage_match"] ) )
        game["gf_damage_match"] = gettime();

    if ( isDefined( game["gf_damage_init"] ) )
        return;

    for ( i = 0; i < level.players.size; i++ )
    {
        player = level.players[i];
        player.pers["gf_damage"] = 0;
        player.pers["gf_damage_match"] = game["gf_damage_match"];
        player gf_syncDamageScore();
    }

    game["gf_damage_init"] = 1;
}

gf_syncCaptureScore()
{
    if ( !isDefined( self.pers["captures"] ) )
        self.pers["captures"] = 0;

    self.captures = self.pers["captures"];
}

gf_awardOvertimeCapture()
{
    if ( !isDefined( self.pers["captures"] ) )
        self.pers["captures"] = 0;

    self.pers["captures"]++;
    self.captures = self.pers["captures"];

    
    
    
    self thread maps\mp\gametypes\_rank::giveRankXP( "capture" );

    
    
    
    
    
    
    
    
    
    
    
    
    
    
    self maps\mp\_medals::positionSecure();

    
    
    
    
    
    self thread gf_showScorePopup( 3, 3 );
}

gf_initDamageScore()
{
    if ( !isDefined( game["gf_damage_match"] ) )
        game["gf_damage_match"] = gettime();

    if ( !isDefined( self.pers["gf_damage_match"] ) || self.pers["gf_damage_match"] != game["gf_damage_match"] )
    {
        self.pers["gf_damage"] = 0;
        self.pers["gf_damage_match"] = game["gf_damage_match"];
    }

    self gf_syncDamageScore();
}

gf_syncDamageScore()
{
    if ( !isDefined( self.pers["gf_damage"] ) )
        self.pers["gf_damage"] = 0;

    gf_setPlayerScoreSilent( self, self.pers["gf_damage"] );
}




gf_setPlayerScoreSilent( player, score )
{
    if ( score == player.pers["score"] )
        return;
    player.pers["score"] = score;
    player.score         = player.pers["score"];
    player notify( "update_playerscore_hud" );
}






















































gf_statBump( key, n )
{
    if ( !isDefined( self.pers[key] ) )
        self.pers[key] = 0;
    self.pers[key] += n;
}

gf_statGet( key )
{
    if ( !isDefined( self.pers[key] ) )
        return 0;
    return self.pers[key];
}















gf_statCountsPair( attacker, victim )
{
    return ( isDefined( attacker ) && isDefined( victim )
        && gf_isHuman( attacker ) && gf_isHuman( victim ) );
}

gf_statNoteKill( attacker, sMeansOfDeath )
{
    
    
    
    
    
    if ( !isDefined( level.gf_roundActive ) || !level.gf_roundActive )
        return;

    
    
    if ( gf_isHuman( self )
        && !( isDefined( attacker ) && isPlayer( attacker ) && attacker != self && !gf_isHuman( attacker ) ) )
        self gf_statBump( "gf_stD", 1 );

    if ( !isDefined( attacker ) || !isPlayer( attacker ) || attacker == self )
        return;
    if ( !gf_statCountsPair( attacker, self ) )
        return;   
    if ( !isDefined( attacker.pers["team"] ) || !isDefined( self.pers["team"] ) )
        return;
    if ( attacker.pers["team"] == self.pers["team"] )
        return;   

    attacker gf_statBump( "gf_stK", 1 );
    if ( isDefined( sMeansOfDeath ) && sMeansOfDeath == "MOD_HEAD_SHOT" )
        attacker gf_statBump( "gf_stHS", 1 );
}







gf_statMatchId()
{
    if ( !isDefined( game["gf_statMatchId"] ) )
        game["gf_statMatchId"] = "" + randomIntRange( 100000, 1000000 ) + gettime();
    return game["gf_statMatchId"];
}








gf_statNoteSpawn()
{
    if ( !gf_isHuman( self ) )
        return;
    team = self.pers["team"];
    if ( !isDefined( team ) || ( team != "allies" && team != "axis" ) )
        return;

    
    
    
    if ( !isDefined( level.gf_statHumans ) || !isDefined( level.gf_statHumansRound )
        || level.gf_statHumansRound != game["roundsplayed"] )
    {
        level.gf_statHumans = [];
        level.gf_statHumans["allies"] = 0;
        level.gf_statHumans["axis"]   = 0;
        level.gf_statHumansRound = game["roundsplayed"];
    }
    level.gf_statHumans[team]++;

    
    
    self gf_statBump( "gf_stRounds", 1 );
    if ( !isDefined( self.pers["gf_stFirst"] ) )
        self.pers["gf_stFirst"] = game["roundsplayed"];
}















gf_statHumansSpawned( roundNum )
{
    counts = [];
    counts["allies"] = 0;
    counts["axis"]   = 0;
    if ( isDefined( level.gf_statHumans ) && isDefined( level.gf_statHumansRound )
        && level.gf_statHumansRound == roundNum )
    {
        counts["allies"] = level.gf_statHumans["allies"];
        counts["axis"]   = level.gf_statHumans["axis"];
    }
    return counts;
}














gf_statFlushRound( winner, roundNum )
{
    matchid = gf_statMatchId();
    humans  = gf_statHumansSpawned( roundNum );

    
    
    
    
    
    
    
    if ( humans["allies"] > 0 && humans["axis"] > 0 )
        game["gf_statMatchHvH"] = 1;

    players = level.players;
    for ( i = 0; i < players.size; i++ )
    {
        player = players[i];
        if ( !isDefined( player ) || !gf_isHuman( player ) )
            continue;

        
        
        guid = "" + player getGuid();
        if ( guid == "" || guid == "0" )
            continue;

        team = "";
        if ( isDefined( player.pers["team"] ) )
            team = player.pers["team"];

        
        
        humanOpp = 0;
        if ( team == "allies" ) humanOpp = humans["axis"];
        else if ( team == "axis" ) humanOpp = humans["allies"];

        rw = 0;
        if ( isDefined( winner ) && winner != "tie" && team == winner && humanOpp > 0
            && isDefined( player.pers["gf_spawnedRound"] )
            && player.pers["gf_spawnedRound"] == roundNum )
            rw = 1;

        k   = player gf_statGet( "gf_stK" );
        d   = player gf_statGet( "gf_stD" );
        a   = player gf_statGet( "gf_stA" );
        hs  = player gf_statGet( "gf_stHS" );
        dmg = player gf_statGet( "gf_stDmg" );

        
        
        
        
        capNow = player gf_statGet( "captures" );
        cap = capNow - ( player gf_statGet( "gf_stCapMark" ) );
        if ( cap < 0 ) cap = capNow;
        if ( humanOpp == 0 ) cap = 0;

        
        
        player.pers["gf_stK"]   = 0;
        player.pers["gf_stD"]   = 0;
        player.pers["gf_stA"]   = 0;
        player.pers["gf_stHS"]  = 0;
        player.pers["gf_stDmg"] = 0;
        player.pers["gf_stCapMark"] = capNow;

        if ( k == 0 && d == 0 && a == 0 && hs == 0 && dmg == 0 && cap == 0 && rw == 0 )
            continue;

        logPrint( "GF_STAT;" + matchid + ";" + roundNum + ";" + guid + ";" + team + ";"
            + k + ";" + d + ";" + a + ";" + hs + ";" + dmg + ";" + cap + ";" + rw + ";"
            + player.name + "\n" );
    }
}












gf_statRankLevel( player )
{
    if ( !isDefined( player.pers["rank"] ) || !isDefined( level.rankTable ) )
        return 0;

    rankId = player.pers["rank"];
    if ( !isDefined( level.rankTable[ rankId ] ) || !isDefined( level.rankTable[ rankId ][ 14 ] ) )
        return 0;

    return int( level.rankTable[ rankId ][ 14 ] );
}









gf_statEmitMatch( result )
{
    humansA = 0;
    humansX = 0;
    players = level.players;
    for ( i = 0; i < players.size; i++ )
    {
        player = players[i];
        if ( !isDefined( player ) || !gf_isHuman( player ) || !isDefined( player.pers["team"] ) )
            continue;
        if ( player.pers["team"] == "allies" )    humansA++;
        else if ( player.pers["team"] == "axis" ) humansX++;
    }
    
    
    
    
    
    if ( humansA == 0 || humansX == 0 )
    {
        if ( !isDefined( game["gf_statMatchHvH"] ) || !game["gf_statMatchHvH"] )
            return;
    }

    matchid = gf_statMatchId();
    mapname = getDvar( "mapname" );
    
    
    
    scoreA = [[level._getTeamScore]]( "allies" );
    scoreX = [[level._getTeamScore]]( "axis" );
    rounds = game["roundsplayed"];
    for ( i = 0; i < players.size; i++ )
    {
        player = players[i];
        if ( !isDefined( player ) || !gf_isHuman( player ) )
            continue;

        
        
        guid = "" + player getGuid();
        if ( guid == "" || guid == "0" )
            continue;

        team = "";
        if ( isDefined( player.pers["team"] ) )
            team = player.pers["team"];
        if ( team != "allies" && team != "axis" )
            continue;   

        letter = "T";
        if ( result == "allies" || result == "axis" )
        {
            if ( team == result ) letter = "W";
            else                  letter = "L";
        }

        
        
        
        
        
        rank = gf_statRankLevel( player );
        plev = 0;
        if ( isDefined( player.pers["plevel"] ) )
            plev = int( player.pers["plevel"] );

        
        
        
        played = player gf_statGet( "gf_stRounds" );
        first  = -1;
        if ( isDefined( player.pers["gf_stFirst"] ) )
            first = player.pers["gf_stFirst"];

        
        
        
        logPrint( "GF_MATCH;" + matchid + ";" + mapname + ";" + guid + ";" + letter + ";"
            + rank + ";" + plev + ";" + team + ";" + scoreA + ";" + scoreX + ";" + rounds + ";"
            + played + ";" + first + ";" + player.name + "\n" );
    }
}



















gf_roundLogStart()
{
    level.gf_rdLiveMs = gettime();
    level.gf_rdKills  = 0;

    c      = gf_roundLogRoster();
    scoreA = [[level._getTeamScore]]( "allies" );
    scoreX = [[level._getTeamScore]]( "axis" );
    logPrint( "GF_ROUNDSTART;" + gf_statMatchId() + ";" + game["roundsplayed"] + ";" + getDvar( "mapname" ) + ";"
        + c["hA"] + ";" + c["bA"] + ";" + c["hX"] + ";" + c["bX"] + ";" + scoreA + ";" + scoreX + ";"
        + gf_roundLogMode() + ";" + gf_roundLogLoadout() + "\n" );
}





gf_onEndGameHook( winner )
{
    level thread gf_roundLogEnd( winner );
}










gf_roundLogEnd( winner )
{
    roundNum = game["roundsplayed"];
    reason   = "external";
    src      = "normal";
    if ( isDefined( level.gf_rdViaEndRound ) && level.gf_rdViaEndRound )
    {
        reason = "unknown";
        if ( isDefined( level.gf_endReasonKey ) )
            reason = level.gf_endReasonKey;
        if ( isDefined( level.gf_rdSource ) )
            src = level.gf_rdSource;
    }
    else if ( isDefined( level.gf_rdAdminEnd ) && level.gf_rdAdminEnd )
    {
        reason = "admin";
        src    = "admin";
    }
    else if ( isDefined( level.forcedEnd ) && level.forcedEnd )
    {
        reason = "forceend";
        src    = "admin";
    }
    
    
    if ( reason == "restart" )
        roundNum++;

    w = "none";
    if ( isDefined( winner ) )
        w = winner;

    
    
    if ( reason != "restart" && reason != "forceend" )
    {
        letter = "T";
        if ( w == "allies" )    letter = "A";
        else if ( w == "axis" ) letter = "X";
        if ( !isDefined( game["gf_rdSeq"] ) )
            game["gf_rdSeq"] = "";
        game["gf_rdSeq"] += letter;
    }

    now       = gettime();
    liveMs    = -1;
    firstDmg  = -1;
    firstKill = -1;
    otMs      = 0;
    if ( isDefined( level.gf_rdLiveMs ) )
    {
        liveMs = now - level.gf_rdLiveMs;
        if ( isDefined( level.gf_rdFirstDmgMs ) )
            firstDmg = level.gf_rdFirstDmgMs - level.gf_rdLiveMs;
        if ( isDefined( level.gf_rdFirstKillMs ) )
            firstKill = level.gf_rdFirstKillMs - level.gf_rdLiveMs;
    }
    if ( isDefined( level.gf_rdOtStartMs ) )
        otMs = now - level.gf_rdOtStartMs;

    deaths = 0;
    if ( isDefined( level.gf_rdKills ) )
        deaths = level.gf_rdKills;

    a      = gf_roundLogAlive( "allies" );
    x      = gf_roundLogAlive( "axis" );
    h      = gf_statHumansSpawned( roundNum );
    scoreA = [[level._getTeamScore]]( "allies" );
    scoreX = [[level._getTeamScore]]( "axis" );

    logPrint( "GF_ROUND;" + gf_statMatchId() + ";" + roundNum + ";" + getDvar( "mapname" ) + ";"
        + w + ";" + reason + ";" + src + ";"
        + liveMs + ";" + firstDmg + ";" + firstKill + ";" + otMs + ";"
        + a["hp"] + ";" + x["hp"] + ";" + a["n"] + ";" + x["n"] + ";"
        + scoreA + ";" + scoreX + ";" + deaths + ";" + h["allies"] + ";" + h["axis"] + ";"
        + gf_roundLogLoadout() + "\n" );
}









gf_roundLogKill( attacker, sWeapon, sMeansOfDeath, sHitLoc )
{
    if ( !isDefined( level.gf_roundActive ) || !level.gf_roundActive )
        return;
    if ( !isDefined( level.gf_rdKills ) )
        level.gf_rdKills = 0;
    level.gf_rdKills++;

    now = gettime();
    t   = -1;
    if ( isDefined( level.gf_rdLiveMs ) )
        t = now - level.gf_rdLiveMs;

    vNum  = self getEntityNumber();
    vTeam = "";
    if ( isDefined( self.pers["team"] ) )
        vTeam = self.pers["team"];
    vKind = "B";
    if ( gf_isHuman( self ) )
        vKind = "H";
    vo = self.origin;

    aNum  = -1;
    aTeam = "";
    aKind = "W";
    aHp   = 0;
    ao    = vo;
    dist  = -1;
    if ( isDefined( attacker ) && isPlayer( attacker ) )
    {
        aNum = attacker getEntityNumber();
        if ( isDefined( attacker.pers["team"] ) )
            aTeam = attacker.pers["team"];
        if ( attacker == self )
            aKind = "S";
        else if ( gf_isHuman( attacker ) )
            aKind = "H";
        else
            aKind = "B";
        if ( isDefined( attacker.health ) && attacker.health > 0 )
            aHp = attacker.health;
        ao   = attacker.origin;
        dist = int( distance( ao, vo ) );

        if ( aKind != "S" && aTeam != vTeam && !isDefined( level.gf_rdFirstKillMs ) )
            level.gf_rdFirstKillMs = now;
    }

    weapon = "none";
    if ( isDefined( sWeapon ) )
        weapon = sWeapon;
    mod = "none";
    if ( isDefined( sMeansOfDeath ) )
        mod = sMeansOfDeath;
    loc = "none";
    if ( isDefined( sHitLoc ) )
        loc = sHitLoc;

    logPrint( "GF_KILL;" + gf_statMatchId() + ";" + game["roundsplayed"] + ";" + t + ";"
        + vNum + ";" + vTeam + ";" + vKind + ";" + aNum + ";" + aTeam + ";" + aKind + ";" + aHp + ";"
        + weapon + ";" + mod + ";" + loc + ";" + dist + ";"
        + int( vo[0] ) + ";" + int( vo[1] ) + ";" + int( vo[2] ) + ";"
        + int( ao[0] ) + ";" + int( ao[1] ) + ";" + int( ao[2] ) + "\n" );
}






gf_roundLogMatchEnd( result )
{
    scoreA = [[level._getTeamScore]]( "allies" );
    scoreX = [[level._getTeamScore]]( "axis" );
    seq = "";
    if ( isDefined( game["gf_rdSeq"] ) )
        seq = game["gf_rdSeq"];
    hvh = 0;
    if ( isDefined( game["gf_statMatchHvH"] ) && game["gf_statMatchHvH"] )
        hvh = 1;
    c = gf_roundLogRoster();
    logPrint( "GF_MATCHEND;" + gf_statMatchId() + ";" + getDvar( "mapname" ) + ";" + result + ";"
        + scoreA + ";" + scoreX + ";" + game["roundsplayed"] + ";" + hvh + ";"
        + c["hA"] + ";" + c["bA"] + ";" + c["hX"] + ";" + c["bX"] + ";" + seq + "\n" );
}


gf_roundLogRoster()
{
    c = [];
    c["hA"] = 0;
    c["bA"] = 0;
    c["hX"] = 0;
    c["bX"] = 0;
    players = level.players;
    for ( i = 0; i < players.size; i++ )
    {
        p = players[i];
        if ( !isDefined( p ) || !isDefined( p.pers["team"] ) )
            continue;
        side = "";
        if ( p.pers["team"] == "allies" )
            side = "A";
        else if ( p.pers["team"] == "axis" )
            side = "X";
        else
            continue;
        if ( gf_isHuman( p ) )
            c["h" + side]++;
        else if ( gf_isRealBot( p ) )
            c["b" + side]++;
    }
    return c;
}


gf_roundLogAlive( team )
{
    r = [];
    r["hp"] = 0;
    r["n"]  = 0;
    if ( !isDefined( level.alivePlayers ) || !isDefined( level.alivePlayers[team] ) )
        return r;
    arr = level.alivePlayers[team];
    for ( i = 0; i < arr.size; i++ )
    {
        p = arr[i];
        if ( isDefined( p ) && isDefined( p.health ) && p.health > 0 )
        {
            r["hp"] += p.health;
            r["n"]++;
        }
    }
    return r;
}

gf_roundLogMode()
{
    if ( isDefined( level.gf_largeMode ) && level.gf_largeMode )
        return "large";
    return "small";
}



gf_roundLogLoadout()
{
    if ( !isDefined( level.gf_currentLoad ) )
        return "";
    l = level.gf_currentLoad;
    return gf_roundLogTok( l["primary"] ) + "/" + gf_roundLogTok( l["secondary"] ) + "/"
        + gf_roundLogTok( l["lethal"] ) + "/" + gf_roundLogTok( l["tactical"] ) + "/"
        + gf_roundLogTok( l["equip"] );
}

gf_roundLogTok( t )
{
    if ( !isDefined( t ) )
        return "";
    return t;
}

gf_queueHealthHUDUpdate()
{
    if ( isDefined( level.gf_healthUpdateQueued ) && level.gf_healthUpdateQueued )
        return;

    level.gf_healthUpdateQueued = true;
    level thread gf_doQueuedHealthHUDUpdate();
}

gf_doQueuedHealthHUDUpdate()
{
    wait 0.05;
    level.gf_healthUpdateQueued = false;

    gf_forceHealthHUDUpdate();
}

gf_forceHealthHUDUpdate()
{
    level notify( "gf_health_hud_update" );
}

gf_onOneLeftEvent( team )
{
    if ( isDefined( level.gf_roundEnding ) && level.gf_roundEnding )
        return;

    if ( !isDefined( level.gf_roundActive ) || !level.gf_roundActive )
        return;

    if ( team != "allies" && team != "axis" )
        return;

    if ( !isDefined( level.gf_warnedLastPlayer ) )
        level.gf_warnedLastPlayer = [];

    if ( isDefined( level.gf_warnedLastPlayer[team] ) )
        return;

    level.gf_warnedLastPlayer[team] = true;

    
    
    if ( level.alivePlayers[team].size <= 0 )
        return;
    player = level.alivePlayers[team][0];

    player maps\mp\gametypes\_globallogic_audio::leaderDialogOnPlayer( "last_one" );
    player playLocalSound( "mus_last_stand" );
}

gf_onRoundSwitch()
{
    if ( !isDefined( game["switchedsides"] ) )
        game["switchedsides"] = false;

    game["switchedsides"] = !game["switchedsides"];
    level.halftimeType = "halftime";

    maps\mp\gametypes\_globallogic::resetOutcomeForAllPlayers();
}







gf_getTeamHP( team )
{
    total = 0;
    arr = level.alivePlayers[team];
    for ( i = 0; i < arr.size; i++ )
    {
        p = arr[i];
        if ( isDefined( p ) && isDefined( p.health ) && p.health > 0 )
            total += p.health;
    }
    return total;
}

gf_getHPWinner()
{
    alliesHP = gf_getTeamHP( "allies" );
    axisHP   = gf_getTeamHP( "axis"   );

    if ( alliesHP > axisHP )
        return "allies";
    if ( axisHP > alliesHP )
        return "axis";

    return "tie";
}
















gf_reasonText( reason, winner )
{
    isTie = ( !isDefined( winner ) || winner == "tie" );

    if ( reason == "capture" )
        return "Objective Captured";

    if ( reason == "elim" )
    {
        if ( isTie )
            return "Both Teams Eliminated";
        return "Team Eliminated";
    }

    
    if ( isTie )
        return "Time Expired - Equal Health";
    return "Time Expired - Health Advantage";
}



gf_setEndReason( reason, winner )
{
    level.gf_endReasonText = gf_reasonText( reason, winner );
    level.gf_endReasonKey  = reason;
}
