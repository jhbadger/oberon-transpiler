<VERSION ZIP>
<CONSTANT RELEASEID 2>
<SETG USE-SCORING? T>
<DELAY-DEFINITION DARKNESS-F>
<INSERT-FILE "parser">

<CONSTANT GAME-BANNER
"DERELICT ECHOES|
An Interactive Sci-Fi Mystery in ZIL">

;"Points: stimpack 5, coolant leak 5, data chip 10, relay fuse 5, monster 10, escape 15"
<CONSTANT MAX-SCORE 50>

;"Global Resource Tracking"
<GLOBAL POWER-LEVEL 100>          ;"drains 2 a turn until the reactor is back at full power"
<GLOBAL RADIATION-TOLERANCE 25>   ;"turns of coolant exposure you survive; the stimpack raises it"

;"==========================================================================="
;" Syntax & Grammar Definitions"
;"==========================================================================="

<SYNTAX HELLO = V-HELLO>

<ROUTINE V-HELLO ()
    <TELL "You speak into the silence, but get no response." CR>>

<SYNTAX KISS OBJECT = V-KISS>

<ROUTINE V-KISS ()
    <TELL "That would be inappropriate." CR>>

<SYNTAX LIGHT OBJECT (FIND DEVICEBIT) (TOUCH) = V-TURN-ON>

<SYNTAX ATTACK OBJECT (FIND ATTACKBIT) (TOUCH) WITH OBJECT (HAVE HELD CARRIED) = V-ATTACK>

;"The standard library has no ASK ABOUT; the topic must be in sight"
<SYNTAX ASK OBJECT (FIND PERSONBIT) ABOUT OBJECT = V-ASK-ABOUT>

<ROUTINE V-ASK-ABOUT ()
    <TELL "That doesn't seem like something worth asking about." CR>>

<SYNTAX REPAIR OBJECT = V-REPAIR>
<VERB-SYNONYM REPAIR FIX SEAL PATCH>

<ROUTINE V-REPAIR ()
    <TELL "You can't repair " T ,PRSO "." CR>>

<SYNTAX INJECT OBJECT (HAVE HELD CARRIED) = V-INJECT>
<VERB-SYNONYM INJECT USE>

<ROUTINE V-INJECT ()
    <TELL "You can't use " T ,PRSO " that way." CR>>

;"==========================================================================="
;" Game Initialization & Setup"
;"==========================================================================="

<ROUTINE GO ()
    <CRLF>
    <TELL "ALERT: Primary power failure on Starlight Relay Alpha." CR>
    <TELL "You wake up on the deck floor, the station hum dead around you..." CR>
    <CRLF>
    <V-VERSION>

    <SETG HERE ,AIRLOCK>
    <MOVE ,PLAYER ,HERE>
    <V-LOOK>

    ;"Start the radiation hazard daemon running every turn"
    <QUEUE I-RADIATION -1>
    ;"Start the power drain daemon running every turn"
    <QUEUE I-POWER-DRAIN -1>
    <MAIN-LOOP>>

;"==========================================================================="
;" Darkness Customization"
;"==========================================================================="

<REPLACE-DEFINITION DARKNESS-F
    <ROUTINE DARKNESS-F (ARG)
        <COND (<=? .ARG ,M-LOOK>
               <TELL "It is pitch black. The shadow of something monstrous looms unseen." CR>)
              (<=? .ARG ,M-SCOPE?>
               <T? <SCOPE-STAGE? VEHICLE GENERIC INVENTORY GLOBALS>>)
              (<=? .ARG ,M-NOW-DARK>
               <TELL "The light dies. Cold shadows swallow the corridor." CR>)
              (<=? .ARG ,M-NOW-LIT>
               <TELL "The gloom is forced back by light." CR CR>
               <RFALSE>)
              (ELSE <RFALSE>)>>>

;"==========================================================================="
;" Global Daemons & Hazards"
;"==========================================================================="

<GLOBAL RAD-LEVEL 0>

;"The ruptured coolant pipe in Engineering floods the station with radiation until it is sealed."
<ROUTINE I-RADIATION ()
    <SETG RAD-LEVEL <+ ,RAD-LEVEL 1>>
    <COND (<==? ,RAD-LEVEL <- ,RADIATION-TOLERANCE 8>>
           <TELL "Your Geiger counter clicks rapidly. The coolant breach is poisoning the air." CR>)
          (<G=? ,RAD-LEVEL ,RADIATION-TOLERANCE>
           <JIGS-UP "Radiation sickness overwhelms your central nervous system. You collapse onto the cold deck plates.">)>>

;"Routine to slowly drain station power"
<ROUTINE I-POWER-DRAIN ()
    <SETG POWER-LEVEL <- ,POWER-LEVEL 2>>
    <COND (<==? ,POWER-LEVEL 10>
           <TELL "The station lights flicker violently. Critical power levels detected!" CR>)
          (<L=? ,POWER-LEVEL 0>
           <JIGS-UP "The station goes completely dark, and vital systems fail. You are stranded in the void.">)>>

;"==========================================================================="
;" Room 1: Airlock (Lit Starting Room)"
;"==========================================================================="

<ROOM AIRLOCK
    (IN ROOMS)
    (DESC "Depressurized Airlock")
    (FLAGS LIGHTBIT)
    (EAST TO MED-BAY)
    (ACTION AIRLOCK-F)>

<ROUTINE AIRLOCK-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "You are standing in the entry airlock of the derelict station. Emergency strips flicker weakly overhead. An inner hatchway leads east into the station interior." CR>)>>

<OBJECT FLASH-BATON
    (IN AIRLOCK)
    (DESC "plasma baton")
    (SYNONYM BATON LIGHT LAMP FLASH-BATON)
    (ADJECTIVE PLASMA FLASH)
    (FLAGS TAKEBIT DEVICEBIT)
    (ACTION BATON-F)>

<ROUTINE BATON-F ()
    <COND (<VERB? EXAMINE>
           <COND (<FSET? ,FLASH-BATON ,LIGHTBIT>
                  <TELL "The plasma baton burns with a bright, crackling blue beam." CR>)
                 (T
                  <TELL "A heavy plasma baton, currently deactivated." CR>)>)

          (<VERB? TURN-ON>
           <COND (<FSET? ,FLASH-BATON ,LIGHTBIT>
                  <TELL "It is already humming with life!" CR>)
                 (T
                  <FSET ,FLASH-BATON ,LIGHTBIT>
                  <FSET ,FLASH-BATON ,ONBIT>
                  <TELL "You snap the ignition switch. The plasma baton flares to life!" CR>
                  <NOW-LIT?>
                  <RTRUE>)>)

          (<VERB? TURN-OFF>
           <COND (<FSET? ,FLASH-BATON ,LIGHTBIT>
                  <FCLEAR ,FLASH-BATON ,LIGHTBIT>
                  <FCLEAR ,FLASH-BATON ,ONBIT>
                  <TELL "The plasma beam dies out." CR>
                  <NOW-DARK?>
                  <RTRUE>)
                 (T
                  <TELL "It is already off." CR>)>)>>

;"==========================================================================="
;" Room 2: Dark Corridor (Unlit Room)"
;"==========================================================================="

<ROOM DARK-CORRIDOR
    (IN ROOMS)
    (DESC "Dark Corridor")
    (WEST TO MED-BAY)
    (NORTH TO COMMAND-DECK)
    (ACTION DARK-CORRIDOR-F)>

<ROUTINE DARK-CORRIDOR-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "You are in a long corridor scarred by claw marks and scorched bulkheads. The passage leads back west to the Med-Bay, and north toward the Command Deck." CR>)>>

<OBJECT ACCESS-CARD
    (IN DARK-CORRIDOR)
    (DESC "encrypted keycard")
    (SYNONYM CARD KEYCARD KEY)
    (ADJECTIVE ENCRYPTED ACCESS)
    (FLAGS TAKEBIT TOOLBIT VOWELBIT)>

;"==========================================================================="
;" Room 3: Med-Bay (Home of the Friendly Android)"
;"==========================================================================="

<ROOM MED-BAY
    (IN ROOMS)
    (DESC "Med-Bay")
    (FLAGS LIGHTBIT)
    (WEST TO AIRLOCK)
    (EAST TO DARK-CORRIDOR)
    (NORTH TO ENGINEERING-DECK)
    (ACTION MED-BAY-F)>

<ROUTINE MED-BAY-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Racked medical supplies lie shattered across the floor. An operational Android stands quietly beside a diagnostic bay. Exits lie west to the airlock, east to a dark hallway, and north through a heavy bulkhead door into Engineering." CR>)>>

<OBJECT EVE
    (IN MED-BAY)
    (DESC "Eve the Synthetic")
    (SYNONYM EVE ANDROID SYNTHETIC HERSELF)
    (ADJECTIVE FRIENDLY SYNTHETIC)
    (FLAGS PERSONBIT FEMALEBIT NARTICLEBIT)
    (ACTION EVE-F)>

;"Eve hands over the data chip the first time she is greeted or asked about herself"
<ROUTINE EVE-GIVES-CHIP ()
    <COND (<IN? ,DATA-CHIP ,EVE>
           <MOVE ,DATA-CHIP ,PLAYER>
           <TELL "A port in Eve's wrist clicks open, and she presses a data chip into your hand. 'This holds the override code for the Reactor Core. Insert it into the main console below Engineering.'" CR>)>>

<ROUTINE EVE-F ()
    <COND
        ;"Commands directly to Eve"
        (<==? ,WINNER ,EVE>
           <COND (<VERB? HELLO>
                  <TELL "Eve offers a gentle smile. 'Hello, survivor. I am Eve, class-4 medical unit. How may I assist?'" CR>
                  <EVE-GIVES-CHIP>
                  <RTRUE>)
                 (T
                  <TELL "Eve tilts her head gently. 'My programming limits me from executing that directive.'" CR>
                  <RTRUE>)>)

        ;"Standard interactions with Eve"
        (<VERB? EXAMINE>
           <TELL "Eve is a sleek, friendly android with silver trim and expressive synthetic eyes. She seems undamaged by the catastrophe">
           <COND (<IN? ,DATA-CHIP ,EVE>
                  <TELL ". A data port on her wrist blinks patiently">)>
           <TELL "." CR>)

        (<VERB? KISS>
           <TELL "Eve gently steps back, her expression remaining polite and calm. 'I am a class-4 medical unit, not a companion model. Romance is not part of my programming.'" CR>)

        (<VERB? TELL>
           <TELL "Eve tilts her head, listening intently." CR>
           <RFALSE>)

        (<VERB? TELL-ABOUT ASK-ABOUT>
           <COND (<==? ,PRSI ,ACCESS-CARD>
                  <TELL "Eve nods. 'That is the chief officer's clearance card. It opens the escape pod on the Command Deck.'" CR>)
                 (<==? ,PRSI ,EVE>
                  <TELL "Eve smiles warmly. 'I was built to safeguard station personnel. The specimen that escaped containment hates bright light, and the chief officer dropped his clearance card in the eastern hallway.'" CR>
                  <EVE-GIVES-CHIP>
                  <RTRUE>)
                 (<==? ,PRSI ,DATA-CHIP>
                  <TELL "Eve scans the chip with a diagnostic lens. 'This is a primary system key. It holds the necessary override code for the Reactor Core.'" CR>)
                 (<==? ,PRSI ,FUSE>
                  <TELL "'A relay fuse. The reactor console cannot reach full power without one.'" CR>)
                 (T
                  <TELL "Eve tilts her head. 'I don't have any information on that.'" CR>)>)

        (<VERB? ATTACK>
           <TELL "Eve effortlessly sidesteps your strike. 'Violence will not resolve our predicament, human.'" CR>)

        (<OR <AND <VERB? PUT-IN> <==? ,PRSI ,EVE>>
             <AND <VERB? GIVE> <==? ,PRSI ,EVE>>>
           <COND (<==? ,PRSO ,DATA-CHIP>
                  <TELL "Eve gently pushes the chip back. 'It belongs in the reactor console, not in me.'" CR>)
                 (T
                  <TELL "Eve politely declines " T ,PRSO "." CR>)>)>>

<OBJECT FIRST-AID-KIT
    (IN MED-BAY)
    (DESC "medical kit")
    (SYNONYM KIT MEDKIT PACKAGE)
    (ADJECTIVE FIRST-AID MEDICAL)
    (FLAGS CONTBIT TAKEBIT OPENBIT)
    (CAPACITY 10)>

<OBJECT STIM-PACK
    (IN FIRST-AID-KIT)
    (DESC "stimpack")
    (SYNONYM STIM STIMPACK HYPO)
    (ADJECTIVE HYPER)
    (FLAGS TAKEBIT)
    (ACTION STIM-PACK-F)>

<ROUTINE STIM-PACK-F ()
    <COND (<AND <VERB? TAKE> <NOT <FSET? ,STIM-PACK ,TOUCHBIT>>>
           <MOVE ,STIM-PACK ,PLAYER>
           <FSET ,STIM-PACK ,TOUCHBIT>
           <SETG SCORE <+ ,SCORE 5>>
           <TELL "You pocket the stimpack. You feel a sudden surge of hope!" CR>)
          (<VERB? EXAMINE>
           <TELL "An anti-radiation hypo. Injecting it would buy you time in a contaminated area." CR>)
          (<VERB? INJECT EAT>
           <REMOVE ,STIM-PACK>
           <SETG RADIATION-TOLERANCE <+ ,RADIATION-TOLERANCE 20>>
           <TELL "You jab the stimpack into your thigh. A cold rush clears your head and steadies your hands." CR>)>>

;"Critical Data Chip held by Eve until she hands it over"
<OBJECT DATA-CHIP
    (IN EVE)
    (DESC "corrupted data chip")
    (SYNONYM CHIP MODULE)
    (ADJECTIVE CRITICAL DATA CORRUPTED)
    (FLAGS TAKEBIT TOOLBIT)>

;"==========================================================================="
;" Room 4: Command Deck (Monster & Security Gate)"
;"==========================================================================="

<ROOM COMMAND-DECK
    (IN ROOMS)
    (DESC "Command Deck Entrance")
    (FLAGS LIGHTBIT)
    (SOUTH TO DARK-CORRIDOR)
    (DOWN TO VENT-SHAFT)
    (ACTION COMMAND-DECK-F)>

<ROUTINE COMMAND-DECK-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "You stand before the main blast doors of the Bridge, beside the hatch of an escape pod.">
           <COND (<IN? ,MONSTER ,COMMAND-DECK>
                  <TELL " A hulking monstrosity lurks near the terminal!">)>
           <TELL " A corridor leads south, and a vent grille opens in the floor." CR>)>>

<OBJECT MONSTER
    (IN COMMAND-DECK)
    (DESC "shadow xenomorph")
    (SYNONYM MONSTER XENOMORPH ALIEN BEAST)
    (ADJECTIVE SHADOW HULKING)
    (FLAGS PERSONBIT ATTACKBIT)
    (ACTION MONSTER-F)>

<ROUTINE MONSTER-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A terrifying creature made of teeth, talons, and dark chitin. It hates bright light and specialized electromagnetic pulses." CR>)

          (<VERB? ATTACK>
           <COND (<AND <IN? ,FLASH-BATON ,PLAYER> <FSET? ,FLASH-BATON ,LIGHTBIT>>
                  <REMOVE ,MONSTER>
                  <SETG SCORE <+ ,SCORE 10>>
                  <TELL "You thrust the glowing plasma baton at the beast! Shrieking in pain from the blazing beam, the monster retreats into the ventilation shafts!" CR>)
                 (<IN? ,EMERGENCY-STUNNER ,PLAYER>
                  <REMOVE ,MONSTER>
                  <SETG SCORE <+ ,SCORE 10>>
                  <TELL "You deploy the stunner! The creature collapses into a stunned heap, defeated." CR>)
                 (T
                  <JIGS-UP "You attempt to fight the beast barehanded. It lunges instantly, gutting you in a single stroke.">)>)>>

;"High-power item for the monster"
<OBJECT EMERGENCY-STUNNER
    (IN COMMAND-DECK)
    (DESC "emergency stunner")
    (SYNONYM STUNNER PULSE)
    (ADJECTIVE HIGH-POWER ELECTRIC EMERGENCY)
    (FLAGS TAKEBIT TOOLBIT VOWELBIT)>

<OBJECT ESCAPE-POD-DOOR
    (IN COMMAND-DECK)
    (DESC "pod hatch")
    (SYNONYM DOOR HATCH POD)
    (ADJECTIVE HEAVY BLAST ESCAPE)
    (FLAGS NDESCBIT OPENABLEBIT LOCKEDBIT)
    (ACTION ESCAPE-POD-DOOR-F)>

<ROUTINE ESCAPE-POD-DOOR-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A heavy escape pod hatch with a card reader. Its status light is ">
           <COND (<NOT <FSET? ,REACTOR-TERMINAL ,LIGHTBIT>> <TELL "dark: the pod has no power." CR>)
                 (<FSET? ,ESCAPE-POD-DOOR ,LOCKEDBIT> <TELL "red: locked." CR>)
                 (T <TELL "green." CR>)>)

          (<VERB? OPEN ENTER>
           <COND (<IN? ,MONSTER ,COMMAND-DECK>
                  <JIGS-UP "As you reach for the hatch, the monster strikes you down from behind!">)
                 (<NOT <FSET? ,REACTOR-TERMINAL ,LIGHTBIT>>
                  <TELL "The hatch controls are dead. The pod needs main reactor power to launch." CR>)
                 (<FSET? ,ESCAPE-POD-DOOR ,LOCKEDBIT>
                  <TELL "The hatch is locked. The card reader blinks red." CR>)
                 (T
                  <SETG SCORE <+ ,SCORE 15>>
                  <JIGS-UP "You climb into the escape pod and jettison away from the station into safe orbit. You have survived!">)>)

          (<VERB? UNLOCK>
           <COND (<==? ,PRSI ,ACCESS-CARD>
                  <FCLEAR ,ESCAPE-POD-DOOR ,LOCKEDBIT>
                  <TELL "You swipe the keycard through the door terminal. The pod hatch unlocks with a heavy hiss." CR>)
                 (T
                  <TELL "The card reader doesn't accept " T ,PRSI "." CR>)>)>>

;"==========================================================================="
;" Room 5: Engineering Deck (Power Grid & coolant hazard)"
;"==========================================================================="

<ROOM ENGINEERING-DECK
    (IN ROOMS)
    (DESC "Engineering Deck")
    (FLAGS LIGHTBIT)
    (SOUTH TO MED-BAY)
    (EAST TO CARGO-BAY)
    (DOWN TO REACTOR-CORE)
    (NORTH TO VENT-SHAFT)
    (ACTION ENGINEERING-DECK-F)>

<ROUTINE ENGINEERING-DECK-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "Heavy coolant pipes line the steel walls">
           <COND (<IN? ,COOLANT-LEAK ,ENGINEERING-DECK>
                  <TELL ", one of them hiss-venting green vapor">)>
           <TELL ". High-voltage conduits run down toward the Reactor Core below, and a maintenance vent shaft opens to the north. A cargo bay lies east, and south leads back to the Med-Bay." CR>)>>

<OBJECT FUSE-BOX
    (IN ENGINEERING-DECK)
    (DESC "breaker panel")
    (SYNONYM BOX PANEL BREAKER)
    (ADJECTIVE BREAKER ELECTRICAL FUSE)
    (FLAGS CONTBIT OPENABLEBIT)
    (CAPACITY 5)>

<OBJECT FUSE
    (IN FUSE-BOX)
    (DESC "power relay fuse")
    (SYNONYM FUSE RELAY)
    (ADJECTIVE POWER HEAVY RELAY)
    (FLAGS TAKEBIT TOOLBIT)>

<OBJECT COOLANT-LEAK
    (IN ENGINEERING-DECK)
    (DESC "coolant leak")
    (SYNONYM LEAK VAPOR GAS PIPE)
    (ADJECTIVE GREEN TOXIC COOLANT)
    (FLAGS NDESCBIT)
    (ACTION COOLANT-LEAK-F)>

<ROUTINE COOLANT-LEAK-F ()
    <COND (<VERB? EXAMINE>
           <TELL "Corrosive coolant vapor vents from a ruptured pipe, and your Geiger counter crackles near it. Breathing it unprotected will quickly prove fatal." CR>)
          (<VERB? REPAIR>
           <COND (<IN? ,SEALANT-CANISTER ,PLAYER>
                  <REMOVE ,COOLANT-LEAK>
                  <DEQUEUE I-RADIATION>
                  <SETG SCORE <+ ,SCORE 5>>
                  <TELL "You spray thermal sealant over the breach. The hissing stops, the green vapor clears, and your Geiger counter falls silent." CR>)
                 (T
                  <TELL "You need some kind of industrial sealant to repair the pipe." CR>)>)
          (<VERB? TAKE>
           <TELL "You can't take a leak with you." CR>)>>

;"==========================================================================="
;" Room 6: Reactor Core (Deep Power Grid)"
;"==========================================================================="

<ROOM REACTOR-CORE
    (IN ROOMS)
    (DESC "Reactor Chamber")
    (UP TO ENGINEERING-DECK)
    (ACTION REACTOR-CORE-F)>

<ROUTINE REACTOR-CORE-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "You stand on a metal catwalk suspended above the ">
           <COND (<FSET? ,REACTOR-TERMINAL ,LIGHTBIT> <TELL "humming">) (T <TELL "dormant">)>
           <TELL " containment vessel. A master sub-station terminal glows faintly. Metal stairs lead up to Engineering." CR>)>>

;"SYSTEM-ONLINE: the data chip is in; LIGHTBIT: the fuse is in too and the reactor is at full power"
<OBJECT REACTOR-TERMINAL
    (IN REACTOR-CORE)
    (DESC "main reactor console")
    (SYNONYM TERMINAL CONSOLE REACTOR SLOT)
    (ADJECTIVE REACTOR MASTER MAIN)
    (FLAGS NDESCBIT)
    (ACTION REACTOR-TERMINAL-F)>

<ROUTINE REACTOR-FULL-POWER ()
    <FSET ,REACTOR-TERMINAL ,LIGHTBIT>
    <DEQUEUE I-POWER-DRAIN>
    <SETG POWER-LEVEL 100>
    <SETG SCORE <+ ,SCORE 5>>
    <TELL "A low rumble shakes the floor as the reactor reaches full power! Lights blaze on across the station." CR>>

<ROUTINE REACTOR-TERMINAL-F ()
    <COND (<VERB? EXAMINE>
           <COND (<FSET? ,REACTOR-TERMINAL ,LIGHTBIT>
                  <TELL "The main reactor console is fully online, directing primary emergency power across the station! The station systems stabilize." CR>)
                 (<FSET? ,REACTOR-TERMINAL ,SYSTEM-ONLINE>
                  <TELL "The terminal display flashes: 'CRITICAL ERROR: RELAY FUSE MISSING.'" CR>)
                 (T
                  <TELL "The terminal display flashes: 'SYSTEM CRITICAL: CORE DORMANT. DATA REQUIRED.' Below it is a chip slot and an empty fuse socket." CR>)>)

          (<OR <AND <VERB? PUT-IN> <==? ,PRSI ,REACTOR-TERMINAL>>
               <AND <VERB? REPAIR> <==? ,PRSO ,REACTOR-TERMINAL>>>
           <COND (<VERB? REPAIR>
                  <COND (<IN? ,FUSE ,PLAYER> <SETG PRSO ,FUSE>)
                        (<IN? ,DATA-CHIP ,PLAYER> <SETG PRSO ,DATA-CHIP>)
                        (T <TELL "The terminal is missing a primary relay fuse and its override data." CR> <RTRUE>)>)>
           <COND (<==? ,PRSO ,DATA-CHIP>
                  <COND (<FSET? ,REACTOR-TERMINAL ,SYSTEM-ONLINE>
                         <TELL "The reactor console is already running the override." CR>)
                        (T
                         <REMOVE ,DATA-CHIP>
                         <FSET ,REACTOR-TERMINAL ,SYSTEM-ONLINE>
                         <SETG SCORE <+ ,SCORE 10>>
                         <TELL "The chip slides into the console slot. The main reactor hums to life! The display flashes: 'CRITICAL ERROR: RELAY FUSE MISSING.'" CR>)>)
                 (<==? ,PRSO ,FUSE>
                  <COND (<NOT <FSET? ,REACTOR-TERMINAL ,SYSTEM-ONLINE>>
                         <TELL "The fuse socket is dead. The core needs its override data before the relay can carry power." CR>)
                        (T
                         <REMOVE ,FUSE>
                         <TELL "You seat the heavy power relay fuse into the reactor bus." CR>
                         <REACTOR-FULL-POWER>)>)
                 (T
                  <TELL "That doesn't fit the console." CR>)>)>>

;"==========================================================================="
;" Room 7: Ventilation Shaft (Bypassing obstacles)"
;"==========================================================================="

<ROOM VENT-SHAFT
    (IN ROOMS)
    (DESC "Maintenance Vent Shaft")
    (SOUTH TO ENGINEERING-DECK)
    (NORTH TO COMMAND-DECK)
    (ACTION VENT-SHAFT-F)>

<ROUTINE VENT-SHAFT-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "A claustrophobic square tunnel running above the primary decks. Ducting leads south to Engineering and north directly behind the Command Deck blast doors." CR>)>>

<OBJECT SEALANT-CANISTER
    (IN VENT-SHAFT)
    (DESC "canister of thermal sealant")
    (SYNONYM CANISTER SEALANT FOAM SPRAY)
    (ADJECTIVE THERMAL INDUSTRIAL FOAM)
    (FLAGS TAKEBIT TOOLBIT)
    (ACTION SEALANT-CANISTER-F)>

<ROUTINE SEALANT-CANISTER-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A pressurized canister of quick-curing thermal sealant foam." CR>)>>

;"==========================================================================="
;" Room 8: Cargo Bay (Puzzles and Logistics)"
;"==========================================================================="

<ROOM CARGO-BAY
    (IN ROOMS)
    (DESC "Massive Cargo Bay")
    (FLAGS LIGHTBIT)
    (WEST TO ENGINEERING-DECK)
    (ACTION CARGO-BAY-F)>

<ROUTINE CARGO-BAY-F (RARG)
    <COND (<==? .RARG ,M-LOOK>
           <TELL "This enormous cargo bay is filled with stacked crates and forgotten equipment. A large, sealed cryogenic crate stands near a terminal panel." CR>)>>

;"A trap: the crate is safe while it stays locked"
<OBJECT CRATE
    (IN CARGO-BAY)
    (DESC "cryogenic transport crate")
    (SYNONYM CRATE CRYOCRATE LOCKER)
    (ADJECTIVE SEALED INDUSTRIAL CRYOGENIC)
    (FLAGS NDESCBIT CONTBIT LOCKEDBIT OPENABLEBIT)
    (ACTION CRATE-F)>

<ROUTINE CRATE-F ()
    <COND (<VERB? EXAMINE>
           <TELL "A sealed cryogenic crate, rimed with frost. A stencilled warning reads: 'LIVE CRYO-GAS. DO NOT OPEN OUTSIDE A VENTED BAY.'" CR>)

          (<VERB? OPEN>
           <COND (<NOT <FSET? ,CRATE ,LOCKEDBIT>>
                  <JIGS-UP "The crate hisses, releasing a cloud of noxious, frozen gas. You are overcome and freeze to death.">)
                 (T
                  <TELL "The crate is sealed shut. It appears to require a specific access key." CR>)>)

          (<VERB? UNLOCK>
           <COND (<==? ,PRSI ,SENSOR-CARD>
                  <FCLEAR ,CRATE ,LOCKEDBIT>
                  <TELL "The sensor card interfaces with the crate's lock. A heavy *thunk* sounds as the seal disengages." CR>)
                 (T
                  <TELL "The crate's lock doesn't respond to " T ,PRSI "." CR>)>)>>

<OBJECT SENSOR-CARD
    (IN CARGO-BAY)
    (DESC "high-frequency sensor card")
    (SYNONYM CARD KEY)
    (ADJECTIVE HIGH-FREQUENCY SENSOR DIGITAL)
    (FLAGS TAKEBIT TOOLBIT)
    (ACTION SENSOR-CARD-F)>

<ROUTINE SENSOR-CARD-F ()
    <COND (<VERB? EXAMINE>
           <TELL "It is a slim, silver card etched with complex biological and electrical schematics. It seems designed for specialized access." CR>)>>
